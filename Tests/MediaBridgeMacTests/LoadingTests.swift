import Foundation
import Testing

@testable import MediaBridgeMac

/// Holds the first load until `release()`; later loads return at once. Load n returns one song with ID n.
private final class HeldEngine: LibraryEngine, Sendable {
    actor Gate {
        private(set) var loads = 0
        private var isOpen = false
        private var held: CheckedContinuation<Void, Never>?
        private var startWaiter: CheckedContinuation<Void, Never>?

        func load() async -> Int {
            loads += 1
            let number = loads
            if number == 1 {
                startWaiter?.resume()
                startWaiter = nil
                if !isOpen { await withCheckedContinuation { held = $0 } }
            }
            return number
        }

        func firstLoadStarted() async {
            if loads == 0 { await withCheckedContinuation { startWaiter = $0 } }
        }

        func release() {
            isOpen = true
            held?.resume()
            held = nil
        }
    }

    let gate = Gate()
    private let signals: AsyncStream<Void>
    let send: AsyncStream<Void>.Continuation
    init() { (signals, send) = AsyncStream<Void>.makeStream() }

    func load() async throws(MacMusicLibraryError) -> LibrarySnapshot {
        LibrarySnapshot(songs: [Song(id: UInt64(await gate.load()), title: "Song")])
    }
    func changes() -> AsyncStream<Void> { signals }
}

/// Sends `count` change signals, then reports that all of them were consumed.
private struct BurstEngine: LibraryEngine {
    actor Script {
        private var remaining: Int
        private var isDone = false
        private var waiter: CheckedContinuation<Void, Never>?
        init(count: Int) { remaining = count }

        func next() -> Void? {
            if remaining > 0 {
                remaining -= 1
                return ()
            }
            isDone = true
            waiter?.resume()
            waiter = nil
            return nil
        }

        func finished() async {
            if !isDone { await withCheckedContinuation { waiter = $0 } }
        }
    }

    let script: Script
    func load() async throws(MacMusicLibraryError) -> LibrarySnapshot { LibrarySnapshot() }
    func changes() -> AsyncStream<Void> { AsyncStream { await script.next() } }
}

@Suite struct LoadingTests {
    @Test func concurrentFetchesShareOneLoad() async throws {
        let engine = HeldEngine()
        let library = MacMusicLibrary(engine: engine)
        let fetches = (0..<5).map { _ in Task { try await library.fetch().map(\.id) } }
        await engine.gate.firstLoadStarted()
        for _ in 0..<50 { await Task.yield() }
        await engine.gate.release()
        for fetch in fetches { #expect(try await fetch.value == [1]) }
        #expect(await engine.gate.loads == 1)
    }

    @Test func changeDuringLoadIsNotHiddenByTheOldResult() async throws {
        let engine = HeldEngine()
        let library = MacMusicLibrary(engine: engine)
        var changes = await library.changes().makeAsyncIterator()
        let early = Task { try await library.fetch() }
        await engine.gate.firstLoadStarted()
        engine.send.yield()
        _ = await changes.next()

        // A fetch made after the change must not join the load that began before it.
        #expect(try await library.fetch().map(\.id) == [2])
        await engine.gate.release()
        _ = try await early.value
        #expect(try await library.fetch().map(\.id) == [2])
    }

    @Test func reloadIsNotOverwrittenByAnOlderLoad() async throws {
        let engine = HeldEngine()
        let library = MacMusicLibrary(engine: engine)
        let early = Task { try await library.fetch() }
        await engine.gate.firstLoadStarted()
        try await library.reload()
        await engine.gate.release()
        _ = try await early.value
        #expect(try await library.fetch().map(\.id) == [2])
    }

    @Test func failedReloadKeepsTheLoadedLibrary() async throws {
        actor Loads {
            private var count = 0
            func next() -> Int {
                count += 1
                return count
            }
        }
        struct FailsSecondTime: LibraryEngine {
            let loads = Loads()
            func load() async throws(MacMusicLibraryError) -> LibrarySnapshot {
                if await loads.next() == 2 { throw .libraryUnavailable("x") }
                return LibrarySnapshot(songs: [Song(id: 1, title: "A")])
            }
        }
        let library = MacMusicLibrary(engine: FailsSecondTime())
        _ = try await library.fetch()
        await #expect(throws: MacMusicLibraryError.libraryUnavailable("x")) { try await library.reload() }
        #expect(try await library.fetch().map(\.id) == [1])
    }

    @Test func burstOfChangesIsDeliveredOnce() async {
        let script = BurstEngine.Script(count: 20)
        let library = MacMusicLibrary(engine: BurstEngine(script: script))
        let changes = await library.changes()
        await script.finished()
        var delivered = 0
        for await _ in changes { delivered += 1 }
        #expect(delivered == 1)
    }

    @Test func textSearchIgnoresAccents() {
        let songs = [Song(id: 1, title: "Halo", artist: "Beyoncé"), Song(id: 2, title: "Other")]
        #expect(SongQuery.all.matching(text: "beyonce").apply(to: songs).map(\.id) == [1])
    }
}
