/// Everything read from the library in one pass.
struct LibrarySnapshot: Sendable {
    var songs: [Song]
    var playlists: [Playlist]
    init(songs: [Song] = [], playlists: [Playlist] = []) {
        self.songs = songs
        self.playlists = playlists
    }
}

/// Seam between the public API and the Apple framework. Tests inject a stub.
protocol LibraryEngine: Sendable {
    func load() async throws(MacMusicLibraryError) -> LibrarySnapshot

    /// Emits once per "the library changed" signal. Not fine-grained: the source does not say what changed.
    func changes() -> AsyncStream<Void>
}

extension LibraryEngine {
    /// Engines without a change signal never emit.
    func changes() -> AsyncStream<Void> { AsyncStream { $0.finish() } }
}
