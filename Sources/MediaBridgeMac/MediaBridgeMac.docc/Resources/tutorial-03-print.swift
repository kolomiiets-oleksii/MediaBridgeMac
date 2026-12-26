import MediaBridgeMac

let library = MacMusicLibrary()
let top = try await library.fetch(.all.of(kinds: [.song]).sorted(by: .playCount, .reverse).limit(10))

for song in top {
    print(song.playCount, song.title)
}
