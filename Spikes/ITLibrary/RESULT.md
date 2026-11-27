# Spike result: ITLibrary as a macOS reader SDK (2026-11-27)

Run: `swiftc -O main.swift -o <out> && <out>` on macOS 27.0.1, Music 13.7. Unsigned ad-hoc CLI, no prompt, no entitlement, no Apple developer account. This Mac's library only (2210 songs). Not run in a sandboxed app.

## Works
| Check | Result |
|---|---|
| Access | `ITLibrary(apiVersion: "1.1")` opens with no permission prompt from an ad-hoc CLI |
| Speed | init 67-509 ms, `allMediaItems` 290 ms (2213 items), playlists 5 ms, aggregates (artists/albums) 5 ms, RSS 25 MB. Loads everything at once. No paging. |
| Streamed items | Included: 1968 of 2210 songs (89%) are cloud (`isCloud`, `locationType` Remote). Only 242 have a file URL, and those are DRM-protected. |
| Field fill (songs) | title, artist, album, albumArtist, genre, year, duration, track/disc number, artwork flag: ~100%. Play count, last played, date added: 97%. Skip count 73%. Composer 98%. |
| Playlists | 17: 9 system, 8 user. Smart playlists are flagged (kind 1). Items per playlist available. |
| Media kinds | Songs and music videos here. The API has podcast, audiobook, movie, TV, book and others, but this library has none, so those are not tested. |
| IDs | `persistentID` unique (2210/2210), identical across two runs. Stability across a Music.app restart or library rebuild is not tested. |

## Gaps vs MediaBridge `Song`
- **No Apple Music catalog/store ID, no ISRC.** `valueForProperty` probes returned nil. MediaBridge exposes `playbackStoreID`. This blocks reliable cross-source matching; fallback is title + artist + duration (fuzzy).
- Rating 0%, BPM 0%, explicit flag 0% here: unclear if the data is absent or just unset in this library.
- No lyrics field. No `bookmarkTime` (resume position).
- No query/predicate/sort engine: only `allMediaItems` and `allPlaylists`. The reader SDK must filter and sort in memory. Fine at 2k items (5 ms), untested at 50k+.
- Items are Objective-C classes (not Sendable) and the API is synchronous, so the SDK needs its own `Sendable` snapshot types and an async wrapper.
- `persistentID` values are not comparable to iOS `MPMediaEntityPersistentID`. The overview must key items per source.
- `ITLibMediaItem.location` for file items reads the audio file directly; a sandboxed app likely needs the Music read entitlement (not tested).
- No `MPMediaLibraryDidChange` equivalent verified; `ITLibraryDidChangeNotification` exists (macOS 13+), not exercised.

## Verdict on "suitable for an SDK"
Yes for a read-only library SDK on macOS: simple, fast, no account, streamed items included, rich enough for an overview (counts, top played, playlists, play/skip counts, dates). Main weakness is cross-source identity (no store ID or ISRC), which a combined overview has to handle with fuzzy matching or accept per-source lists.

## Not verified
Sandboxed app + entitlement, change notifications, ID stability after restart, large libraries, podcasts/audiobooks/movies, Music.app not running, iCloud Music Library off, a second Mac.
