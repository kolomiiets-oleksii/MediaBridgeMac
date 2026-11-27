/// Read-only access to the Music.app library on this Mac.
///
/// Loads the library once and serves queries from memory; call `reload()` to refresh.
public actor MacMusicLibrary {
    private let engine: any LibraryEngine
    private var cache: LibrarySnapshot?

    public init() { self.engine = ITLibraryEngine() }

    /// For tests and custom sources.
    public init(engine: any LibraryEngine) { self.engine = engine }

    public func fetch(_ query: SongQuery = .all) async throws(MacMusicLibraryError) -> [Song] {
        query.apply(to: try await snapshot().songs)
    }

    public func playlists() async throws(MacMusicLibraryError) -> [Playlist] {
        try await snapshot().playlists
    }

    /// Songs of a playlist, in playlist order. IDs missing from the library are skipped.
    public func songs(in playlist: Playlist) async throws(MacMusicLibraryError) -> [Song] {
        let byID = Dictionary(try await snapshot().songs.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return playlist.songIDs.compactMap { byID[$0] }
    }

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
