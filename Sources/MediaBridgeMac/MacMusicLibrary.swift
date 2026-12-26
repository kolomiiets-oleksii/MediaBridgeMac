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
    /// One element per library change. The cache is dropped before each element is delivered,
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
        let (stream, continuation) = AsyncStream<Void>.makeStream()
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

    private func invalidate() { cache = nil }

    /// Loads the library again, replacing the cached copy.
    ///
    /// ```swift
    /// try await library.reload()
    /// ```
    public func reload() async throws(MacMusicLibraryError) {
        cache = try await engine.load()
    }

    private func snapshot() async throws(MacMusicLibraryError) -> LibrarySnapshot {
        if let cache { return cache }
        let loaded = try await engine.load()
        cache = loaded
        return loaded
    }
}
