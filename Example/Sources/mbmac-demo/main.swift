import Foundation
import MediaBridgeMac
import os

let library = MacMusicLibrary()

// Names from the library are personal, so they keep the default privacy. Numbers are public.
let logger = Logger(subsystem: "MediaBridgeMac.Example", category: "demo")

// `mbmac-demo watch`: log a line when the library changes, until stopped (Ctrl-C).
if CommandLine.arguments.dropFirst().first == "watch" {
    logger.notice("watching; change something in Music (rate, play, add to playlist)...")
    for await _ in await library.changes() {
        do {
            let count = try await library.fetch().count
            logger.notice("library changed, \(count) items")
        } catch {
            logger.error("library changed, but reading it failed: \(error, privacy: .public)")
        }
    }
    exit(0)
}

do {
    let all = try await library.fetch()
    let songs = all.filter { $0.kind == .song }
    logger.notice("items \(all.count), songs \(songs.count), cloud \(songs.filter(\.isCloud).count)")
    let rated = songs.filter { $0.rating > 0 }
    logger.notice("rated \(rated.count), of them computed by Music \(rated.filter(\.isRatingComputed).count)")

    logger.notice("Top played")
    for song in try await library.fetch(.all.of(kinds: [.song]).sorted(by: .playCount, .reverse).limit(5)) {
        logger.notice("  \(song.playCount)x  \(song.title) - \(song.artist ?? "?")")
    }

    logger.notice("Most skipped")
    for song in try await library.fetch(.all.of(kinds: [.song]).sorted(by: .skipCount, .reverse).limit(5)) {
        logger.notice("  \(song.skipCount)x  \(song.title) - \(song.artist ?? "?")")
    }

    let playlists = try await library.playlists()
    logger.notice("Playlists \(playlists.count) (\(playlists.filter { !$0.isSystem }.count) user)")
    for playlist in playlists.filter({ !$0.isSystem }).prefix(5) {
        logger.notice("  \(playlist.name): \(playlist.songIDs.count)")
    }

    logger.notice("Playlists in folders")
    for playlist in playlists {
        guard let folder = playlists.first(where: { $0.id == playlist.parentID }) else { continue }
        logger.notice("  \(folder.name) / \(playlist.name)")
    }
} catch {
    logger.error("could not read the library: \(error, privacy: .public)")
    exit(1)
}
