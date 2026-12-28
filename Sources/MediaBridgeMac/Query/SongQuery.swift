import Foundation

/// The field `SongQuery.sorted(by:_:)` orders by.
public enum SongSortKey: Sendable {
    /// Title, ignoring case.
    case title
    /// Times played.
    case playCount
    /// Times skipped.
    case skipCount
    /// Last played date; never played counts as oldest.
    case lastPlayed
    /// Date added to the library.
    case dateAdded
    /// Length.
    case duration
}

/// In-memory filter + sort + limit. Only what `ITLibrary` data supports.
///
/// ```swift
/// let query = SongQuery.all
///     .of(kinds: [.song])
///     .matching(text: "queen")
///     .sorted(by: .playCount, .reverse)
///     .limit(10)
/// ```
public struct SongQuery: Sendable {
    /// Sort direction. Nested so it does not clash with Foundation's `SortOrder`.
    public enum Order: Sendable {
        /// Ascending.
        case forward
        /// Descending.
        case reverse
    }

    /// Match on title, artist, album and album artist, ignoring case and accents.
    public var text: String?
    /// Item kinds to keep; `nil` keeps all.
    public var kinds: Set<MediaKind>?
    /// `true` keeps cloud items, `false` local ones, `nil` both.
    public var cloudOnly: Bool?
    /// Keep items added after this date.
    public var addedAfter: Date?
    /// Field to sort by.
    public var sortKey: SongSortKey = .title
    /// Sort direction.
    public var order: Order = .forward
    /// Maximum number of results.
    public var limit: Int?

    /// A query for everything, sorted by title.
    public init() {}

    /// Everything, sorted by title.
    public static var all: SongQuery { SongQuery() }

    /// Sets `text`.
    public func matching(text: String) -> SongQuery {
        var q = self
        q.text = text
        return q
    }
    /// Sets `kinds`.
    public func of(kinds: Set<MediaKind>) -> SongQuery {
        var q = self
        q.kinds = kinds
        return q
    }
    /// Sets `cloudOnly`.
    public func cloud(_ value: Bool) -> SongQuery {
        var q = self
        q.cloudOnly = value
        return q
    }
    /// Sets `addedAfter`.
    public func added(after date: Date) -> SongQuery {
        var q = self
        q.addedAfter = date
        return q
    }
    /// Sets `sortKey` and `order`.
    public func sorted(by key: SongSortKey, _ order: Order = .forward) -> SongQuery {
        var q = self
        q.sortKey = key
        q.order = order
        return q
    }
    /// Sets `limit`.
    public func limit(_ n: Int) -> SongQuery {
        var q = self
        q.limit = n
        return q
    }

    func apply(to songs: [Song]) -> [Song] {
        var result = songs.filter(matches)
        result.sort { lhs, rhs in
            let ascending = compare(lhs, rhs)
            return order == .forward ? ascending : compare(rhs, lhs)
        }
        if let limit { result = Array(result.prefix(max(0, limit))) }
        return result
    }

    private func matches(_ song: Song) -> Bool {
        if let kinds, !kinds.contains(song.kind) { return false }
        if let cloudOnly, song.isCloud != cloudOnly { return false }
        if let addedAfter, (song.dateAdded ?? .distantPast) <= addedAfter { return false }
        if let text, !text.isEmpty {
            let fields = [song.title, song.artist, song.albumTitle, song.albumArtist]
            guard fields.contains(where: { $0?.localizedStandardContains(text) == true }) else { return false }
        }
        return true
    }

    /// Strict "lhs sorts before rhs"; ties fall back to title then ID so the order is stable.
    private func compare(_ a: Song, _ b: Song) -> Bool {
        switch sortKey {
        case .title: break
        case .playCount: if a.playCount != b.playCount { return a.playCount < b.playCount }
        case .skipCount: if a.skipCount != b.skipCount { return a.skipCount < b.skipCount }
        case .duration: if a.duration != b.duration { return a.duration < b.duration }
        case .lastPlayed:
            let l = a.lastPlayedDate ?? .distantPast
            let r = b.lastPlayedDate ?? .distantPast
            if l != r { return l < r }
        case .dateAdded:
            let l = a.dateAdded ?? .distantPast
            let r = b.dateAdded ?? .distantPast
            if l != r { return l < r }
        }
        let byTitle = a.title.localizedCaseInsensitiveCompare(b.title)
        if byTitle != .orderedSame { return byTitle == .orderedAscending }
        return a.id < b.id
    }
}
