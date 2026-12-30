import MediaBridgeMac  // not @testable: these tests see only what apps see
import Testing

@Suite struct PublicModelTests {
    @Test func songNeedsOnlyIDAndTitle() {
        let song = Song(id: 1, title: "Halo")
        #expect(song.kind == .song)
        #expect(song.artist == nil)
        #expect(song.playCount == 0)
        #expect(!song.isRatingComputed)
        #expect(song.dateAdded == nil)
    }

    @Test func playlistNeedsOnlyIDAndName() {
        let playlist = Playlist(id: 7, name: "Road trip")
        #expect(playlist.kind == .regular)
        #expect(!playlist.isSystem)
        #expect(playlist.parentID == nil)
        #expect(playlist.songIDs.isEmpty)
    }

    @Test func modelsKeepTheGivenValues() {
        let song = Song(id: 1, title: "Halo", artist: "Beyoncé", playCount: 42, isCloud: true)
        let playlist = Playlist(id: 7, name: "Road trip", kind: .smart, songIDs: [song.id])
        #expect(song.artist == "Beyoncé")
        #expect(song.playCount == 42)
        #expect(song.isCloud)
        #expect(playlist.kind == .smart)
        #expect(playlist.songIDs == [1])
    }
}
