# Getting Started

Add the package, read the songs of your library and follow changes.

## Add the package

In your `Package.swift`:

```swift
.package(url: "https://github.com/kolomiiets-oleksii/MediaBridgeMac.git", from: "0.3.0")
```

Then add `.product(name: "MediaBridgeMac", package: "MediaBridgeMac")` to your target's dependencies. The package needs macOS 13 or later.

## Ask for permission

Add `NSAppleMusicUsageDescription` to your app's Info.plist, with the reason your app reads the library:

```xml
<key>NSAppleMusicUsageDescription</key>
<string>Shows the songs you play most.</string>
```

macOS asks the person for access the first time your app reads the library, and that call waits until they answer. After Don't Allow, calls throw ``MacMusicLibraryError/accessDenied`` and macOS does not ask again; the person can change it in System Settings > Privacy & Security > Media & Apple Music. Without the key, macOS refuses an app built with a current SDK and shows no dialog; the call throws ``MacMusicLibraryError/libraryUnavailable(_:)``.

## Read songs

Create one ``MacMusicLibrary`` and keep it. It loads the library on first use and serves later queries from memory.

```swift
import MediaBridgeMac

let library = MacMusicLibrary()

do {
    let songs = try await library.fetch(.all.of(kinds: [.song]))
    print("\(songs.count) songs")
} catch {
    print("Could not read the Music library: \(error)")
}
```

## Filter and sort

Chain filters, one sort key and a limit on a ``SongQuery``.

```swift
let query = SongQuery.all
    .of(kinds: [.song])
    .matching(text: "queen")
    .sorted(by: .playCount, .reverse)
    .limit(10)
let top = try await library.fetch(query)
```

## Read a playlist

```swift
let playlists = try await library.playlists().filter { !$0.isSystem }
if let first = playlists.first {
    let songs = try await library.songs(in: first)
}
```

## Follow changes

``MacMusicLibrary/changes()`` is experimental. It emits after the library changes (changes in quick succession are merged), and the next fetch sees the new library.

```swift
for await _ in await library.changes() {
    let songs = try await library.fetch()
}
```
