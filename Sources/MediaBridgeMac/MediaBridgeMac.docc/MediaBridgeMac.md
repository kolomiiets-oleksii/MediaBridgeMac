# ``MediaBridgeMac``

Read the user's Music.app library from a macOS app as typed, `Sendable` Swift models.

@Metadata {
    @PageImage(purpose: icon, source: "logo", alt: "MediaBridgeMac logo")
}

## Overview

``MacMusicLibrary`` loads the Music library of the Mac your app runs on (the signed-in user's) once through `iTunesLibrary` and serves queries from memory. It is read-only: no playback, no writes, no network.

```swift
let library = MacMusicLibrary()
let top = try await library.fetch(.all.of(kinds: [.song]).sorted(by: .playCount, .reverse).limit(25))
let playlists = try await library.playlists().filter { !$0.isSystem }
let songs = try await library.songs(in: playlists[0])
```

Build a ``SongQuery`` by chaining filters (text, kinds, cloud, date added), one sort key and a limit. ``MacMusicLibrary/changes()`` (experimental) emits after the library changes and drops the cached snapshot, so the next fetch sees the new library.

An app needs `NSAppleMusicUsageDescription` in its Info.plist, and the person must allow access; see <doc:GettingStarted>. A sandboxed app needs no Music entitlement: the Music read-only entitlement is only for reading audio files, which this package does not do.

## Topics

### Essentials

- <doc:GettingStarted>

### Library

- ``MacMusicLibrary``
- ``MacMusicLibraryError``

### Models

- ``Song``
- ``Playlist``
- ``MediaKind``

### Queries

- ``SongQuery``
- ``SongSortKey``
