/// Everything read from the library in one pass.
public struct LibrarySnapshot: Sendable {
    public var songs: [Song]
    public var playlists: [Playlist]
    public init(songs: [Song] = [], playlists: [Playlist] = []) {
        self.songs = songs; self.playlists = playlists
    }
}

/// Seam between the public API and the Apple framework. Tests inject a stub.
public protocol LibraryEngine: Sendable {
    func load() async throws(MacMusicLibraryError) -> LibrarySnapshot

    /// Emits once per "the library changed" signal. Not fine-grained: the source does not say what changed.
    func changes() -> AsyncStream<Void>
}

public extension LibraryEngine {
    /// Engines without a change signal never emit.
    func changes() -> AsyncStream<Void> { AsyncStream { $0.finish() } }
}
