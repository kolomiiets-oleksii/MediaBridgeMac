public struct Playlist: Sendable, Hashable, Identifiable {
    public enum Kind: Sendable, Hashable { case regular, smart, genius, folder, geniusMix }

    public let id: UInt64
    public var name: String
    public var kind: Kind
    /// Built-in Music playlist: the Library master playlist and Apple's distinguished ones (Music, Favourite Songs, ...).
    public var isSystem: Bool
    /// IDs of the items in order; resolve with `MacMusicLibrary.songs(in:)`.
    public var songIDs: [UInt64]

    public init(id: UInt64, name: String, kind: Kind = .regular, isSystem: Bool = false, songIDs: [UInt64] = []) {
        self.id = id; self.name = name; self.kind = kind; self.isSystem = isSystem; self.songIDs = songIDs
    }
}
