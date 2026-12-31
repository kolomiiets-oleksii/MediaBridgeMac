# Changelog

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.3.0] - 2026-12-31

### Added

- `MacMusicLibraryError.accessDenied`: the person did not allow access to the library. A `switch` over the error needs the new case.

### Changed

- `libraryUnavailable` says when the app's Info.plist has no `NSAppleMusicUsageDescription`.

### Fixed

- The documentation says that an app needs `NSAppleMusicUsageDescription` and the person's permission. It said the App Sandbox entitlement was enough.

## [0.2.0] - 2026-12-30

### Added

- Public initializers for `Song` and `Playlist`, for sample data in tests and previews.
- `Song.isRatingComputed`: tells a rating Music computed from one the user set.
- `Playlist.parentID`: the folder a playlist is in.

### Fixed

- `changes()` now reports library changes. It listened for the wrong notification name, so it never fired and the cache was never dropped.

## [0.1.1] - 2026-12-28

### Fixed

- A library change or `reload()` during a load no longer leaves the old library in the cache.
- Calls made while the library is loading share that load instead of each starting their own.

### Changed

- `changes()` merges changes that arrive while you are still handling one.
- Text search ignores accents: "beyonce" finds "Beyoncé".

## [0.1.0] - 2026-12-26

### Added

- `MacMusicLibrary`: read songs and playlists from the Music library on macOS.
- `SongQuery`: filter, sort and limit songs.
- `MacMusicLibrary.changes()` (experimental): one element per library change.
- AppKit example app in `Example/`.
- Getting Started guide and tutorial in the documentation.
- Format check, tests and coverage report in CI.

[Unreleased]: https://github.com/kolomiiets-oleksii/MediaBridgeMac/compare/0.3.0...HEAD
[0.3.0]: https://github.com/kolomiiets-oleksii/MediaBridgeMac/compare/0.2.0...0.3.0
[0.2.0]: https://github.com/kolomiiets-oleksii/MediaBridgeMac/compare/0.1.1...0.2.0
[0.1.1]: https://github.com/kolomiiets-oleksii/MediaBridgeMac/compare/0.1.0...0.1.1
[0.1.0]: https://github.com/kolomiiets-oleksii/MediaBridgeMac/releases/tag/0.1.0
