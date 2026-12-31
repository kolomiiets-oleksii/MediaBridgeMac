<div align="center">
  <img src="Sources/MediaBridgeMac/MediaBridgeMac.docc/Resources/logo@2x.png" width="200" alt="MediaBridgeMac logo">
</div>

# MediaBridgeMac

[![Swift versions](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fkolomiiets-oleksii%2FMediaBridgeMac%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/kolomiiets-oleksii/MediaBridgeMac)
[![Platforms](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fkolomiiets-oleksii%2FMediaBridgeMac%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/kolomiiets-oleksii/MediaBridgeMac)

A Swift package for macOS apps: read the user's Music.app library as typed, `Sendable` Swift models. Sibling of [MediaBridge](https://github.com/kolomiiets-oleksii/MediaBridge) (iOS, MediaPlayer). Read-only, built on `iTunesLibrary`.

**Status: early release. The API may change before 1.0.**

[Documentation](https://swiftpackageindex.com/kolomiiets-oleksii/MediaBridgeMac/documentation)

Requires macOS 13+, Swift 6.

## Installation

```swift
.package(url: "https://github.com/kolomiiets-oleksii/MediaBridgeMac.git", from: "0.2.0")
```

```swift
.target(name: "YourApp", dependencies: [.product(name: "MediaBridgeMac", package: "MediaBridgeMac")])
```

## Usage

```swift
import MediaBridgeMac

let library = MacMusicLibrary()

// Songs: filter, sort, limit. Runs in memory over one loaded snapshot.
let top = try await library.fetch(.all.of(kinds: [.song]).sorted(by: .playCount, .reverse).limit(25))
let recent = try await library.fetch(.all.added(after: .now.addingTimeInterval(-30 * 86_400)))
let search = try await library.fetch(.all.matching(text: "beatles"))   // title, artist, album, album artist

// Playlists, and the songs of one in playlist order.
let playlists = try await library.playlists().filter { !$0.isSystem }
let songs = try await library.songs(in: playlists[0])

// Changes (experimental): emits after the library changes; the next fetch sees the new library.
for await _ in await library.changes() {
    print("library now has \(try await library.fetch().count) items")
}
```

- The library loads once on first use and is served from memory. `reload()` refreshes it by hand; `changes()` drops the cache for you.
- Errors are typed: `MacMusicLibraryError.accessDenied` when the person did not allow access, `libraryUnavailable` when the library cannot be opened, for example without `NSAppleMusicUsageDescription` (see [Permission and sandbox](#permission-and-sandbox)).

## What it can read

Your app reads the Music library of the Mac it runs on, for the signed-in macOS user. It cannot reach another Mac, an iPhone or the Apple Music catalog: no network, no iCloud API, no playback, no writes. Cloud songs appear as library entries (`Song.isCloud`), with the same metadata.

## Permission and sandbox

Add `NSAppleMusicUsageDescription` to your app's Info.plist, with the reason your app reads the library:

```xml
<key>NSAppleMusicUsageDescription</key>
<string>Shows the songs you play most.</string>
```

- macOS asks the person for access the first time your app reads the library. The first call, for example `fetch()`, waits until they answer.
- After Don't Allow, calls throw `accessDenied` and macOS does not ask again. The person can change it in System Settings > Privacy & Security > Media & Apple Music.
- Without the key, macOS refuses an app built with a current SDK and shows no dialog. The call throws `libraryUnavailable`.
- A tool started from a terminal may show no dialog, so test the permission in an app.

A sandboxed app needs the App Sandbox entitlement and no Music entitlement. `com.apple.security.assets.music.read-only` is only for reading the audio files, which this package does not do. Checked on macOS 27.2 with Apple Development signing and the hardened runtime; Developer ID and App Store signing are not tested.

## Demo and tests

```sh
cd Example
swift run mbmac-app           # AppKit window with a table of songs

export OS_ACTIVITY_DT_MODE=YES # show log messages in the terminal
swift run mbmac-demo          # counts, top played, most skipped, playlists
swift run mbmac-demo watch    # a line when the library changes, Ctrl-C to stop
```

The demo writes to the system log with `Logger`. In Console, filter by the subsystem `MediaBridgeMac.Example`; song and playlist names show as `<private>` there.

Run the tests with `swift test` in the package folder.

## Contributing and license

See [CONTRIBUTING.md](CONTRIBUTING.md). [MIT](LICENSE) licensed.
