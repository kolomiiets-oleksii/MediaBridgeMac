# Spike result: reader inside a sandboxed app (2026-11-28)

Run: `Spikes/Sandbox/check.sh` on macOS 27.0.1, Music 13.7, library of 2210 songs. The demo is wrapped in an app bundle, ad-hoc signed with the hardened runtime (`-o runtime`) and App Sandbox entitlements. No developer account.

| Variant | Entitlements | Result |
|---|---|---|
| sandboxOnly | `app-sandbox` | Full library read: 2213 items, 1968 cloud songs, playlists |
| sandboxMusicReadOnly | `app-sandbox`, `assets.music.read-only` | Same |

Sandbox applied: macOS created a container for each bundle ID on its first run, and no sandbox denials were logged.

## Read
- Reading library **metadata** (songs, playlists, counts, dates) needs no Music entitlement in a sandboxed app.
- `com.apple.security.assets.music.read-only` is still expected for reading the **audio files** behind `ITLibMediaItem.location`. This package does not read files, so it does not need it. Not tested.

## Not verified
- Developer ID or App Store signing (needs the paid program). Ad-hoc + hardened runtime is the closest local check.
- First-launch privacy prompts on another Mac or another user account. None appeared here.
