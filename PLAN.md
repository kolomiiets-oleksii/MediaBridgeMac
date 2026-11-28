# MediaBridgeMac: plan (draft, 2026-11-27)

STATUS: proof of concept (see the open PR). Spike and evidence: `Spikes/ITLibrary/` (`RESULT.md`).

## What it is
A small Swift package that READS the Music.app library on a Mac, as typed models. Sibling of MediaBridge (iOS, MediaPlayer). Read-only. No playback, no editing. Combining iPhone and Mac data is the job of the consuming app, not this package.

## Reach (answer to "does iTunes mean all platforms?")
No. `ITLibrary` reads the Music library of the Mac the app runs on, on macOS (and Mac Catalyst). It is not a cross-platform API.
- iPhone/iPad/Vision: MediaBridge (MediaPlayer), on the device itself.
- Mac: this package.
- Apple Music songs you added to the library show up on the Mac through iCloud Music Library (89% of the test Mac's songs are cloud items). Files that exist only on the iPhone and are not synced do not (UNVERIFIED, test it).
- Windows iTunes, Android, Spotify, other apps: not covered. Each would be its own reader.

## Naming (pattern)
MediaBridge = "bridge to MediaPlayer" (repo description: "Swift bridge for MPMediaLibrary integration"). Pattern: `<Domain>Bridge`, one package per platform framework, README tagline "<what> in modern Swift, built on <framework>".
| Candidate | For | Against |
|---|---|---|
| `MediaBridgeMac` (recommended) | sorts next to MediaBridge in lists and Swift Package Index; `import MediaBridgeMac`; says which platform; engine-neutral, so a MusicKit fallback does not make it a lie | the two share type names (see below) |
| `ITunesLibraryBridge` | exact about the engine | engine named in the product; the name ages if the engine is swapped |
| `MusicBridge` | short | too close to MediaBridge; says nothing about Mac |
Repo `MediaBridgeMac`, module `MediaBridgeMac`, library product `MediaBridgeMac`, tag format as MediaBridge uses (`MediaBridgeMac x.y.z`).
Type-name clash: both packages want `Song`, `Album`, `Artist`, `Playlist`. A target that imports both gets ambiguous names. Decision: keep the names (same mental model, copies the MediaBridge look), and an app that imports both qualifies (`MediaBridge.Song`) only in its adapter files, since it maps both into its own model anyway.

## Folder layout (mirrors MediaBridge)
```
MediaBridgeMac/
  Package.swift            swift-tools 6.0, Swift 6 mode, .macOS(.v13), product MediaBridgeMac
  Sources/
    Models/                Song, Album, Artist, Playlist, MediaKind  (Sendable value snapshots)
    Query/                 key-path filter + sort, in memory
    Engine/                protocol LibraryEngine + ITLibraryEngine (the only file importing iTunesLibrary)
    MacMusicLibrary.swift  public entry: fetch, playlists, changes
  Tests/                   business logic only, against a stub engine
  Example/                 tiny Mac app or CLI that lists the library
  Spikes/ITLibrary/        kept as evidence
  README.md CHANGELOG.md LICENSE CONTRIBUTING.md
```
macOS 13 because `ITLibraryDidChangeNotification` is macOS 13+. (ITLibrary itself works from 10.14; lowering it costs the change stream.)

## Public API sketch (not final)
```swift
let library = MacMusicLibrary()
let songs = try await library.fetch(Song.query.sorted(by: \.playCount, .reverse).limit(25))
let playlists = try await library.playlists()
for await _ in library.changes { /* refetch */ }
```
- `Song`: id (`UInt64` persistent ID), title, artist, albumTitle, albumArtist, genre, composer, playCount, skipCount, rating, duration, releaseDate, dateAdded, lastPlayedDate, isCloud, isDRMProtected, kind, trackNumber, discNumber, hasArtwork. No `playbackStoreID` (not available from `ITLibrary`).
- Engine seam: `ITLibraryEngine` snapshots `ITLibMediaItem` into `Song` once per load (ITLib objects are not `Sendable`), on a background actor. `LibraryEngine` protocol lets tests inject items.
- Errors: typed throws (`MacMusicLibraryError`): library unavailable, load failed.
- Query: only what the data supports (filter by text fields, media kind, cloud, dates; sort by common keys). No predicate DSL port of MediaBridge's; keep it small.

## Phases (each one small PR)
| # | Task | Done when |
|---|---|---|
| 1 | Package skeleton, CI (build on macOS runner), README stub | `swift build` green on CI |
| 2 | Models + `LibraryEngine` + `ITLibraryEngine` snapshotting | maps spike fields; stub-engine tests green |
| 3 | `MacMusicLibrary.fetch` + in-memory query + playlists | business-logic tests (filter, sort, limit, kind) green |
| 4 | Change stream from `ITLibraryDidChangeNotification` | verified by hand on a real Mac (needs real Music.app; not unit-testable) |
| 5 | Example app/CLI + README + DocC | runs on a real Mac, output in PR |
| 6 | 0.1.0 release (user approval, public repo decision) | tag + GitHub release |
| 7 | Consumer adapter (in the consuming app) | out of scope here |
Tests follow the standing rule: unit tests for business logic only (mapping, filter, sort, counts); no UI or appearance tests; no delays or timing.

## Risks and unknowns
- No store ID or ISRC: cross-source matching with iOS data is fuzzy (title, artist, duration).
- `ITLibrary` is synchronous ObjC from 2012-2016; no deprecation found, no replacement from Apple. MusicKit `MusicLibraryRequest` (macOS 14+) is the fallback behind the same API.
- Checked 2026-11-28: sandboxed + hardened-runtime app reads metadata with no Music entitlement (`Spikes/Sandbox/RESULT.md`); 50k synthetic songs query in ~300 ms (debug).
- Not tested: change notification on a real library, ID stability after a Music restart, podcasts/audiobooks/movies, iCloud Music Library off, Developer ID / App Store signing.
- Docs require a code-signed app; the ad-hoc CLI and an ad-hoc signed sandboxed bundle both worked.

## Competitors / prior art (GitHub search, 2026-11-27)
Searched repos by name and code (`import iTunesLibrary`, Swift). Method limits: GitHub search only; no Swift Package Index, no web search. Absence is "not found", not proof.
Result: no reusable Swift package that wraps `ITLibrary` as a typed SDK was found. What exists:
| Project | What | Why not a competitor |
|---|---|---|
| `bolsinga/itunes_json` (6★, pushed 2026-11-27, no license) | Swift package: `iTunes` library + `tunes` CLI that emit JSON from `iTunesLibrary` or MusicKit | Closest. Exports JSON for his own site/database; requires macOS 27 / swift-tools 6.4; no license so it cannot be reused |
| `zadr/iTunesLibraryExample` (35★, 2013) | Objective-C sample app | A sample, old |
| `ferranlala/aoide-iTunes` (2★, 2022, AGPL) | Exporter into the author's Aoide music-database; has an `ITLibraryProtocol` | App-specific, AGPL |
| `ferranlala/ituneslibrary-rs` (1★, 2020), `eugenehp/rswift` (9★) | Rust bindings | Different language |
| `Desbeers/AppleScriptMusic` (7★, 2022) | Controls Music via AppleScript | Different engine |
| ~20 apps (Muse, Wamp, CocoaSwiftPlayer, Song-Rating, ...) | call `ITLibrary` directly | Each rolls its own, which supports the gap |
Also: the old `iTunes Music Library.xml` parsers (C#, Java, Smalltalk) target a file Music.app no longer writes by default.
Read: the niche is open. The value of `MediaBridgeMac` is the same as MediaBridge's: typed `Sendable` models, async/await, key-path queries, a test seam. Small audience (Mac developers who read the Music library), so keep the scope small.

