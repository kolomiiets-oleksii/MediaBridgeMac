/// Kind of a library item. Raw values match `ITLibMediaItemMediaKind`.
public enum MediaKind: Sendable, Hashable {
    /// A song.
    case song
    /// A music video.
    case musicVideo
    /// A podcast episode.
    case podcast
    /// An audiobook.
    case audiobook
    /// A movie.
    case movie
    /// A TV show episode.
    case tvShow
    /// A book.
    case book
    /// Anything else.
    case other
}
