import Foundation

/// Value snapshot of one library item. Safe to pass across concurrency domains.
public struct Song: Sendable, Hashable, Identifiable {
    /// Persistent ID of the item in the Music library. Not comparable to iOS `MPMediaEntityPersistentID`.
    public let id: UInt64
    public var title: String
    public var artist: String?
    public var albumTitle: String?
    public var albumArtist: String?
    public var genre: String
    public var composer: String
    public var kind: MediaKind
    public var playCount: Int
    public var skipCount: Int
    public var rating: Int
    public var duration: TimeInterval
    public var releaseDate: Date?
    public var dateAdded: Date?
    public var lastPlayedDate: Date?
    public var trackNumber: Int
    public var discNumber: Int
    public var isCloud: Bool
    public var isDRMProtected: Bool
    public var hasArtwork: Bool

    public init(
        id: UInt64, title: String, artist: String? = nil, albumTitle: String? = nil,
        albumArtist: String? = nil, genre: String = "", composer: String = "",
        kind: MediaKind = .song, playCount: Int = 0, skipCount: Int = 0, rating: Int = 0,
        duration: TimeInterval = 0, releaseDate: Date? = nil, dateAdded: Date? = nil,
        lastPlayedDate: Date? = nil, trackNumber: Int = 0, discNumber: Int = 0,
        isCloud: Bool = false, isDRMProtected: Bool = false, hasArtwork: Bool = false
    ) {
        self.id = id; self.title = title; self.artist = artist; self.albumTitle = albumTitle
        self.albumArtist = albumArtist; self.genre = genre; self.composer = composer
        self.kind = kind; self.playCount = playCount; self.skipCount = skipCount
        self.rating = rating; self.duration = duration; self.releaseDate = releaseDate
        self.dateAdded = dateAdded; self.lastPlayedDate = lastPlayedDate
        self.trackNumber = trackNumber; self.discNumber = discNumber
        self.isCloud = isCloud; self.isDRMProtected = isDRMProtected; self.hasArtwork = hasArtwork
    }
}
