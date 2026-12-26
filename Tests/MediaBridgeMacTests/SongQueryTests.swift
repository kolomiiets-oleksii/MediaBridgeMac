import Foundation
import Testing

@testable import MediaBridgeMac

struct StubEngine: LibraryEngine {
    var snapshot: LibrarySnapshot
    func load() async throws(MacMusicLibraryError) -> LibrarySnapshot { snapshot }
}

private let songs: [Song] = [
    Song(id: 1, title: "Alpha", artist: "Ann", playCount: 5, skipCount: 1, isCloud: true),
    Song(id: 2, title: "beta", artist: "Bob", albumTitle: "Greatest", playCount: 9, skipCount: 0, isCloud: false),
    Song(id: 3, title: "Gamma", artist: "Ann", kind: .musicVideo, playCount: 9, skipCount: 4, isCloud: true),
    Song(id: 4, title: "Delta", playCount: 0, dateAdded: Date(timeIntervalSince1970: 2_000), isCloud: false),
]

@Suite struct SongQueryTests {
    @Test func sortsByPlayCountDescendingWithTitleTieBreak() {
        let result = SongQuery.all.sorted(by: .playCount, .reverse).apply(to: songs)
        #expect(result.map(\.id) == [3, 2, 1, 4])
    }

    @Test func titleSortIgnoresCase() {
        #expect(SongQuery.all.apply(to: songs).map(\.id) == [1, 2, 4, 3])
    }

    @Test func limitKeepsFirstN() {
        #expect(SongQuery.all.sorted(by: .playCount, .reverse).limit(2).apply(to: songs).map(\.id) == [3, 2])
    }

    @Test func textMatchesTitleArtistAndAlbumCaseInsensitively() {
        #expect(Set(SongQuery.all.matching(text: "ann").apply(to: songs).map(\.id)) == [1, 3])
        #expect(SongQuery.all.matching(text: "GREAT").apply(to: songs).map(\.id) == [2])
    }

    @Test func filtersByKindAndCloud() {
        #expect(SongQuery.all.of(kinds: [.musicVideo]).apply(to: songs).map(\.id) == [3])
        #expect(Set(SongQuery.all.cloud(true).apply(to: songs).map(\.id)) == [1, 3])
    }

    @Test func addedAfterExcludesItemsWithoutDate() {
        let result = SongQuery.all.added(after: Date(timeIntervalSince1970: 1_000)).apply(to: songs)
        #expect(result.map(\.id) == [4])
    }

    @Test func negativeLimitReturnsEmpty() {
        #expect(SongQuery.all.limit(-1).apply(to: songs).isEmpty)
    }
}

@Suite struct MacMusicLibraryTests {
    @Test func playlistSongsKeepOrderAndSkipMissingIDs() async throws {
        let playlist = Playlist(id: 10, name: "Mix", songIDs: [3, 99, 1])
        let library = MacMusicLibrary(
            engine: StubEngine(snapshot: LibrarySnapshot(songs: songs, playlists: [playlist])))
        #expect(try await library.songs(in: playlist).map(\.id) == [3, 1])
        #expect(try await library.playlists().map(\.name) == ["Mix"])
    }

    @Test func fetchServesFromCacheUntilReload() async throws {
        actor Counter {
            var n = 0
            func bump() { n += 1 }
            var value: Int { n }
        }
        let counter = Counter()
        struct CountingEngine: LibraryEngine {
            let counter: Counter
            func load() async throws(MacMusicLibraryError) -> LibrarySnapshot {
                await counter.bump()
                return LibrarySnapshot(songs: [Song(id: 1, title: "A")])
            }
        }
        let library = MacMusicLibrary(engine: CountingEngine(counter: counter))
        _ = try await library.fetch()
        _ = try await library.fetch()
        #expect(await counter.value == 1)
        try await library.reload()
        #expect(await counter.value == 2)
    }

    @Test func engineErrorsSurface() async {
        struct Failing: LibraryEngine {
            func load() async throws(MacMusicLibraryError) -> LibrarySnapshot { throw .libraryUnavailable("x") }
        }
        let library = MacMusicLibrary(engine: Failing())
        await #expect(throws: MacMusicLibraryError.libraryUnavailable("x")) { try await library.fetch() }
    }
}

@Suite struct ChangeStreamTests {
    /// Engine whose library content differs per load and whose change signal is driven by the test.
    final class ScriptedEngine: LibraryEngine, Sendable {
        actor Counter {
            private var n = 0
            func next() -> Int {
                n += 1
                return n
            }
        }
        private let loads = Counter()
        let signals: AsyncStream<Void>
        let send: AsyncStream<Void>.Continuation
        init() { (signals, send) = AsyncStream<Void>.makeStream() }
        func load() async throws(MacMusicLibraryError) -> LibrarySnapshot {
            let n = await loads.next()
            return LibrarySnapshot(songs: [Song(id: UInt64(n), title: "load \(n)")])
        }
        func changes() -> AsyncStream<Void> { signals }
    }

    @Test func changeDropsCacheSoNextFetchSeesNewLibrary() async throws {
        let engine = ScriptedEngine()
        let library = MacMusicLibrary(engine: engine)
        #expect(try await library.fetch().map(\.id) == [1])
        #expect(try await library.fetch().map(\.id) == [1])

        var iterator = await library.changes().makeAsyncIterator()
        engine.send.yield()
        _ = await iterator.next()
        #expect(try await library.fetch().map(\.id) == [2])
    }

    @Test func streamEndsWhenEngineStreamEnds() async {
        let engine = ScriptedEngine()
        let library = MacMusicLibrary(engine: engine)
        var iterator = await library.changes().makeAsyncIterator()
        engine.send.finish()
        #expect(await iterator.next() == nil)
    }

    @Test func engineWithoutSignalNeverEmits() async {
        let library = MacMusicLibrary(engine: StubEngine(snapshot: LibrarySnapshot()))
        var iterator = await library.changes().makeAsyncIterator()
        #expect(await iterator.next() == nil)
    }
}
