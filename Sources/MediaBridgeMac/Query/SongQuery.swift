import Foundation

public enum SongSortKey: Sendable { case title, playCount, skipCount, lastPlayed, dateAdded, duration }
public enum SortOrder: Sendable { case forward, reverse }

/// In-memory filter + sort + limit. Only what `ITLibrary` data supports.
public struct SongQuery: Sendable {
    public var text: String?
    public var kinds: Set<MediaKind>?
    public var cloudOnly: Bool?
    public var addedAfter: Date?
    public var sortKey: SongSortKey = .title
    public var order: SortOrder = .forward
    public var limit: Int?

    public init() {}

    public static var all: SongQuery { SongQuery() }

    public func matching(text: String) -> SongQuery { var q = self; q.text = text; return q }
    public func of(kinds: Set<MediaKind>) -> SongQuery { var q = self; q.kinds = kinds; return q }
    public func cloud(_ value: Bool) -> SongQuery { var q = self; q.cloudOnly = value; return q }
    public func added(after date: Date) -> SongQuery { var q = self; q.addedAfter = date; return q }
    public func sorted(by key: SongSortKey, _ order: SortOrder = .forward) -> SongQuery {
        var q = self; q.sortKey = key; q.order = order; return q
    }
    public func limit(_ n: Int) -> SongQuery { var q = self; q.limit = n; return q }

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
            guard fields.contains(where: { $0?.localizedCaseInsensitiveContains(text) == true }) else { return false }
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
            let l = a.lastPlayedDate ?? .distantPast, r = b.lastPlayedDate ?? .distantPast
            if l != r { return l < r }
        case .dateAdded:
            let l = a.dateAdded ?? .distantPast, r = b.dateAdded ?? .distantPast
            if l != r { return l < r }
        }
        let byTitle = a.title.localizedCaseInsensitiveCompare(b.title)
        if byTitle != .orderedSame { return byTitle == .orderedAscending }
        return a.id < b.id
    }
}
