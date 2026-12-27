import Foundation
import MediaBridgeMac

let library = MacMusicLibrary()

// `mbmac-demo watch`: print a line when the library changes, until stopped (Ctrl-C).
if CommandLine.arguments.dropFirst().first == "watch" {
    setvbuf(stdout, nil, _IOLBF, 0)  // line-buffered so piped output shows each change
    print("watching; change something in Music (rate, play, add to playlist)...")
    for await _ in await library.changes() {
        let count = (try? await library.fetch().count).map(String.init) ?? "?"
        print("\(Date().formatted(date: .omitted, time: .standard)) library changed, \(count) items")
    }
    exit(0)
}

do {
    let all = try await library.fetch()
    let songs = all.filter { $0.kind == .song }
    print("items \(all.count), songs \(songs.count), cloud \(songs.filter(\.isCloud).count)")

    print("\nTop played")
    for song in try await library.fetch(.all.of(kinds: [.song]).sorted(by: .playCount, .reverse).limit(5)) {
        print("  \(song.playCount)x  \(song.title) - \(song.artist ?? "?")")
    }

    print("\nMost skipped")
    for song in try await library.fetch(.all.of(kinds: [.song]).sorted(by: .skipCount, .reverse).limit(5)) {
        print("  \(song.skipCount)x  \(song.title) - \(song.artist ?? "?")")
    }

    let playlists = try await library.playlists()
    print("\nPlaylists \(playlists.count) (\(playlists.filter { !$0.isSystem }.count) user)")
    for playlist in playlists.filter({ !$0.isSystem }).prefix(5) {
        print("  \(playlist.name): \(playlist.songIDs.count)")
    }
} catch {
    FileHandle.standardError.write(Data("error: \(error)\n".utf8))
    exit(1)
}
