# MediaBridgeMac

Read the Music.app library on a Mac as typed, `Sendable` Swift models. Sibling of [MediaBridge](https://github.com/kolomiiets-oleksii/MediaBridge) (iOS, MediaPlayer). Read-only, built on `iTunesLibrary`.

**Status: proof of concept.** See `PLAN.md` and `Spikes/ITLibrary/RESULT.md`.

```swift
import MediaBridgeMac

let library = MacMusicLibrary()
let top = try await library.fetch(.all.of(kinds: [.song]).sorted(by: .playCount, .reverse).limit(25))
let playlists = try await library.playlists()
```

Run the demo: `cd Example && swift run mbmac-demo`. Tests: `swift test`.
