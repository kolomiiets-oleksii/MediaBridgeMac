/// One Music playlist.
///
/// ```swift
/// for playlist in try await library.playlists() where !playlist.isSystem {
///     print(playlist.name, playlist.songIDs.count)
/// }
/// ```
public struct Playlist: Sendable, Hashable, Identifiable {
    /// How Music builds the playlist.
    public enum Kind: Sendable, Hashable {
        /// A playlist filled by hand.
        case regular
        /// Filled by rules.
        case smart
        /// Built by Genius.
        case genius
        /// A folder of playlists.
        case folder
        /// A Genius Mix.
        case geniusMix
    }

    /// Persistent ID of the playlist.
    public let id: UInt64
    /// Display name.
    public var name: String
    /// How Music builds the playlist.
    public var kind: Kind
    /// Built-in Music playlist: the Library master playlist and Apple's distinguished ones (Music, Favourite Songs, ...).
    public var isSystem: Bool
    /// ID of the folder the playlist is in; `nil` at the top level.
    ///
    /// ```swift
    /// let playlists = try await library.playlists()
    /// for folder in playlists where folder.kind == .folder {
    ///     let inside = playlists.filter { $0.parentID == folder.id }
    ///     print(folder.name, inside.map(\.name))
    /// }
    /// ```
    public var parentID: UInt64?
    /// IDs of the items in order; resolve with `MacMusicLibrary.songs(in:)`.
    public var songIDs: [UInt64]

    /// Creates a playlist by hand, for example as sample data in tests and previews. This does not add it to the Music library.
    ///
    /// ```swift
    /// let sample = Playlist(id: 1, name: "Road trip", songIDs: [1, 2, 3])
    /// ```
    public init(
        id: UInt64, name: String, kind: Kind = .regular, isSystem: Bool = false, parentID: UInt64? = nil,
        songIDs: [UInt64] = []
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.isSystem = isSystem
        self.parentID = parentID
        self.songIDs = songIDs
    }
}
