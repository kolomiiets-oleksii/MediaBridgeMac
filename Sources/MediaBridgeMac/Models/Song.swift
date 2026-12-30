import Foundation

/// Value snapshot of one library item. Safe to pass across concurrency domains.
///
/// ```swift
/// for song in try await library.fetch() {
///     print(song.title, song.artist ?? "Unknown", song.playCount)
/// }
/// ```
public struct Song: Sendable, Hashable, Identifiable {
    /// Persistent ID of the item in the Music library. Not comparable to iOS `MPMediaEntityPersistentID`.
    public let id: UInt64
    /// Title.
    public var title: String
    /// Artist name.
    public var artist: String?
    /// Album title.
    public var albumTitle: String?
    /// Album artist.
    public var albumArtist: String?
    /// Genre; empty if not set.
    public var genre: String
    /// Composer; empty if not set.
    public var composer: String
    /// What sort of item this is.
    public var kind: MediaKind
    /// Times played.
    public var playCount: Int
    /// Times skipped.
    public var skipCount: Int
    /// Rating from 0 to 100. Music may have computed it; see `isRatingComputed`.
    public var rating: Int
    /// `true` when Music computed `rating`, `false` when the user set it or there is no rating.
    ///
    /// ```swift
    /// let ratedByUser = songs.filter { $0.rating > 0 && !$0.isRatingComputed }
    /// ```
    public var isRatingComputed: Bool
    /// Length in seconds.
    public var duration: TimeInterval
    /// Release date.
    public var releaseDate: Date?
    /// When the item was added to the library.
    public var dateAdded: Date?
    /// When the item was last played.
    public var lastPlayedDate: Date?
    /// Track number on the album.
    public var trackNumber: Int
    /// Disc number.
    public var discNumber: Int
    /// Whether the item is a cloud item rather than a local file.
    public var isCloud: Bool
    /// Whether the item is DRM protected.
    public var isDRMProtected: Bool
    /// Whether artwork is available. The artwork itself is not exposed.
    public var hasArtwork: Bool

    /// Creates a song by hand, for example as sample data in tests and previews. This does not add it to the Music library.
    ///
    /// ```swift
    /// let sample = Song(id: 1, title: "Halo", artist: "Beyoncé", playCount: 42)
    /// ```
    public init(
        id: UInt64, title: String, artist: String? = nil, albumTitle: String? = nil,
        albumArtist: String? = nil, genre: String = "", composer: String = "",
        kind: MediaKind = .song, playCount: Int = 0, skipCount: Int = 0, rating: Int = 0,
        isRatingComputed: Bool = false, duration: TimeInterval = 0, releaseDate: Date? = nil, dateAdded: Date? = nil,
        lastPlayedDate: Date? = nil, trackNumber: Int = 0, discNumber: Int = 0,
        isCloud: Bool = false, isDRMProtected: Bool = false, hasArtwork: Bool = false
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.albumTitle = albumTitle
        self.albumArtist = albumArtist
        self.genre = genre
        self.composer = composer
        self.kind = kind
        self.playCount = playCount
        self.skipCount = skipCount
        self.rating = rating
        self.isRatingComputed = isRatingComputed
        self.duration = duration
        self.releaseDate = releaseDate
        self.dateAdded = dateAdded
        self.lastPlayedDate = lastPlayedDate
        self.trackNumber = trackNumber
        self.discNumber = discNumber
        self.isCloud = isCloud
        self.isDRMProtected = isDRMProtected
        self.hasArtwork = hasArtwork
    }
}
