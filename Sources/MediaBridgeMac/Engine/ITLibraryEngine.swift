import Foundation
import iTunesLibrary

/// The only file that imports `iTunesLibrary`. `ITLib*` objects are not `Sendable`,
/// so they never leave `snapshot()`; callers only see value types.
struct ITLibraryEngine: LibraryEngine {
    func load() async throws(MacMusicLibraryError) -> LibrarySnapshot {
        // Detached: the framework is synchronous and loads the whole library (about 1 s for 2k songs).
        let task = Task.detached(priority: .userInitiated) { () -> Result<LibrarySnapshot, MacMusicLibraryError> in
            do {
                return .success(try Self.snapshot())
            } catch {
                return .failure(.libraryUnavailable(String(describing: error)))
            }
        }
        switch await task.value {
        case .success(let snapshot): return snapshot
        case .failure(let error): throw error
        }
    }

    /// `ITLibraryDidChangeNotification` (macOS 13+) arrives on the distributed notification center.
    func changes() -> AsyncStream<Void> {
        AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            let observer = ObserverBox(
                DistributedNotificationCenter.default().addObserver(
                    forName: .init("ITLibraryDidChangeNotification"), object: nil, queue: nil
                ) { _ in continuation.yield() })
            continuation.onTermination = { _ in
                DistributedNotificationCenter.default().removeObserver(observer.token)
            }
        }
    }

    private final class ObserverBox: @unchecked Sendable {
        let token: NSObjectProtocol
        init(_ token: NSObjectProtocol) { self.token = token }
    }

    private static func snapshot() throws -> LibrarySnapshot {
        let library = try ITLibrary(apiVersion: "1.1")
        let songs = library.allMediaItems.map(Self.song)
        let playlists = library.allPlaylists.map(Self.playlist)
        return LibrarySnapshot(songs: songs, playlists: playlists)
    }

    private static func song(_ item: ITLibMediaItem) -> Song {
        Song(
            id: item.persistentID.uint64Value,
            title: item.title,
            artist: item.artist?.name,
            albumTitle: item.album.title,
            albumArtist: item.album.albumArtist,
            genre: item.genre,
            composer: item.composer,
            kind: kind(item.mediaKind),
            playCount: item.playCount,
            skipCount: item.skipCount,
            rating: item.rating,
            isRatingComputed: item.isRatingComputed,
            duration: TimeInterval(item.totalTime) / 1000,
            releaseDate: item.releaseDate,
            dateAdded: item.addedDate,
            lastPlayedDate: item.lastPlayedDate,
            trackNumber: item.trackNumber,
            discNumber: item.album.discNumber,
            isCloud: item.isCloud,
            isDRMProtected: item.isDRMProtected,
            hasArtwork: item.hasArtworkAvailable
        )
    }

    private static func playlist(_ item: ITLibPlaylist) -> Playlist {
        let kind: Playlist.Kind =
            switch item.kind {
            case .smart: .smart
            case .genius: .genius
            case .folder: .folder
            case .geniusMix: .geniusMix
            default: .regular
            }
        return Playlist(
            id: item.persistentID.uint64Value,
            name: item.name,
            kind: kind,
            // "Library" is the master playlist: primary, but distinguishedKind is none.
            isSystem: item.distinguishedKind != .kindNone || item.isPrimary,
            parentID: item.parentID?.uint64Value,
            songIDs: item.items.map { $0.persistentID.uint64Value }
        )
    }

    private static func kind(_ kind: ITLibMediaItemMediaKind) -> MediaKind {
        switch kind {
        case .kindSong: .song
        case .kindMusicVideo: .musicVideo
        case .kindPodcast: .podcast
        case .kindAudiobook: .audiobook
        case .kindMovie: .movie
        case .kindTVShow: .tvShow
        case .kindBook: .book
        default: .other
        }
    }
}
