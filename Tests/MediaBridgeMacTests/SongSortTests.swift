import Foundation
import Testing

@testable import MediaBridgeMac

@Suite struct SongSortTests {
    private let songs = [
        Song(
            id: 1, title: "A", skipCount: 3, duration: 100,
            dateAdded: Date(timeIntervalSince1970: 300), lastPlayedDate: Date(timeIntervalSince1970: 100)),
        Song(id: 2, title: "B", skipCount: 1, duration: 300, dateAdded: Date(timeIntervalSince1970: 100)),
        Song(
            id: 3, title: "C", skipCount: 2, duration: 200,
            lastPlayedDate: Date(timeIntervalSince1970: 200)),
    ]

    private func ids(_ key: SongSortKey, _ order: SongQuery.Order = .forward) -> [UInt64] {
        SongQuery.all.sorted(by: key, order).apply(to: songs).map(\.id)
    }

    @Test func sortsBySkipCount() {
        #expect(ids(.skipCount) == [2, 3, 1])
    }

    @Test func sortsByDuration() {
        #expect(ids(.duration, .reverse) == [2, 3, 1])
    }

    @Test func neverPlayedCountsAsOldest() {
        #expect(ids(.lastPlayed) == [2, 1, 3])
    }

    @Test func missingDateAddedCountsAsOldest() {
        #expect(ids(.dateAdded) == [3, 2, 1])
    }

    @Test func emptyTextMatchesEverything() {
        #expect(SongQuery.all.matching(text: "").apply(to: songs).count == 3)
    }

    @Test func equalTitlesFallBackToID() {
        let twins = [Song(id: 9, title: "Same"), Song(id: 4, title: "same")]
        #expect(SongQuery.all.apply(to: twins).map(\.id) == [4, 9])
    }
}
