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
}
