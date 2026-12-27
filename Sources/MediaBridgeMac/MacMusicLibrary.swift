/// Read-only access to the Music.app library of the Mac the app runs on, for the signed-in user.
///
/// Loads the library once and serves queries from memory; call `reload()` to refresh.
///
/// ```swift
/// let library = MacMusicLibrary()
/// let songs = try await library.fetch()
/// ```
public actor MacMusicLibrary {
    private let engine: any LibraryEngine
    private var cache: LibrarySnapshot?

    private typealias LoadResult = Result<LibrarySnapshot, MacMusicLibraryError>
    /// The load in progress, shared by everyone who needs the library meanwhile.
    private var loading: Task<LoadResult, Never>?
    /// Goes up with every load and every change, so an outdated load can tell it is outdated.
    private var loadID = 0

    /// Creates a reader for the Music library. Nothing is loaded until first use.
    public init() { self.engine = ITLibraryEngine() }

    /// For tests.
    init(engine: any LibraryEngine) { self.engine = engine }

    /// Songs and other media items matching `query`; by default all of them, sorted by title.
    ///
    /// ```swift
    /// let top = try await library.fetch(.all.sorted(by: .playCount, .reverse).limit(10))
    /// ```
    public func fetch(_ query: SongQuery = .all) async throws(MacMusicLibraryError) -> [Song] {
        query.apply(to: try await snapshot().songs)
    }

    /// All playlists, including built-in ones (see `Playlist.isSystem`).
    ///
    /// ```swift
    /// let mine = try await library.playlists().filter { !$0.isSystem }
    /// ```
    public func playlists() async throws(MacMusicLibraryError) -> [Playlist] {
        try await snapshot().playlists
    }

    /// Songs of a playlist, in playlist order. IDs missing from the library are skipped.
    ///
    /// ```swift
    /// if let first = try await library.playlists().first {
    ///     let songs = try await library.songs(in: first)
    /// }
    /// ```
    public func songs(in playlist: Playlist) async throws(MacMusicLibraryError) -> [Song] {
        let byID = Dictionary(try await snapshot().songs.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return playlist.songIDs.compactMap { byID[$0] }
    }

    /// Experimental: the system change signal is not yet verified against a real library.
    ///
    /// One element after the library changes; changes that arrive while you are still handling
    /// one are merged into a single element. The cache is dropped before each element is delivered,
    /// so the next `fetch` sees the new library. The stream ends when the engine's stream ends
    /// or the consumer stops iterating.
    ///
    /// ```swift
    /// for await _ in await library.changes() {
    ///     let songs = try await library.fetch()
    /// }
    /// ```
    public func changes() -> AsyncStream<Void> {
        let source = engine.changes()
        let (stream, continuation) = AsyncStream<Void>.makeStream(bufferingPolicy: .bufferingNewest(1))
        let task = Task { [weak self] in
            for await _ in source {
                guard let self else { break }
                await self.invalidate()
                continuation.yield()
            }
            continuation.finish()
        }
        continuation.onTermination = { _ in task.cancel() }
        return stream
    }

    private func invalidate() {
        cache = nil
        loading = nil
        loadID += 1
    }

    /// Loads the library again, replacing the cached copy.
    ///
    /// ```swift
    /// try await library.reload()
    /// ```
    public func reload() async throws(MacMusicLibraryError) {
        _ = try await load()
    }

    private func snapshot() async throws(MacMusicLibraryError) -> LibrarySnapshot {
        if let cache { return cache }
        if let loading { return try unwrap(await loading.value) }
        return try await load()
    }

    /// Starts a load that later callers can join. Its result is cached only if no change
    /// or newer load arrived meanwhile.
    private func load() async throws(MacMusicLibraryError) -> LibrarySnapshot {
        loadID += 1
        let id = loadID
        let task = Task { [engine] () -> LoadResult in
            do throws(MacMusicLibraryError) {
                return .success(try await engine.load())
            } catch {
                return .failure(error)
            }
        }
        loading = task
        let result = await task.value
        if id == loadID {
            loading = nil
            if case .success(let loaded) = result { cache = loaded }
        }
        return try unwrap(result)
    }

    private func unwrap(_ result: LoadResult) throws(MacMusicLibraryError) -> LibrarySnapshot {
        switch result {
        case .success(let snapshot): return snapshot
        case .failure(let error): throw error
        }
    }
}
