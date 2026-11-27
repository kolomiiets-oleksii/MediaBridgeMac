// Spike: how well does ITLibrary (macOS iTunesLibrary framework) cover what MediaBridge reads on iOS?
// Build: swiftc -O main.swift -o /tmp/itlib-spike && /tmp/itlib-spike
import Foundation
import iTunesLibrary

func ms(_ block: () throws -> Void) rethrows -> Double {
    let start = DispatchTime.now()
    try block()
    return Double(DispatchTime.now().uptimeNanoseconds - start.uptimeNanoseconds) / 1_000_000
}
func pct(_ n: Int, _ total: Int) -> String { total == 0 ? "-" : String(format: "%d (%.0f%%)", n, Double(n) * 100 / Double(total)) }

var library: ITLibrary!
var error: NSError?
let initMs = ms {
    do { library = try ITLibrary(apiVersion: "1.1") } catch { fputs("INIT FAIL: \(error)\n", stderr); exit(1) }
}
print("init \(Int(initMs)) ms | app \(library.applicationVersion) | api \(library.apiMajorVersion).\(library.apiMinorVersion) | features \(library.features.rawValue)")
print("music folder: \(library.musicFolderLocation?.path ?? "nil")")

var items: [ITLibMediaItem] = []
let itemsMs = ms { items = library.allMediaItems }
var playlists: [ITLibPlaylist] = []
let plMs = ms { playlists = library.allPlaylists }
print("allMediaItems \(items.count) in \(Int(itemsMs)) ms | allPlaylists \(playlists.count) in \(Int(plMs)) ms")

// Media kinds
let kindNames: [UInt: String] = [1: "unknown", 2: "song", 3: "movie", 4: "podcast", 5: "audiobook", 6: "pdfBooklet", 7: "musicVideo", 8: "tvShow", 12: "homeVideo", 14: "ringtone", 17: "voiceMemo", 18: "iTunesU", 19: "book", 20: "pdfBook", 21: "alertTone", 16: "iosApp"]
var byKind: [String: Int] = [:]
for i in items { byKind[kindNames[i.mediaKind.rawValue] ?? "kind\(i.mediaKind.rawValue)", default: 0] += 1 }
print("by kind: \(byKind.sorted { $0.value > $1.value }.map { "\($0.key)=\($0.value)" }.joined(separator: ", "))")

// Songs: field coverage vs MediaBridge Song
let songs = items.filter { $0.mediaKind == .kindSong }
let n = songs.count
print("\n== songs: \(n) ==")
print("cloud (streamed/matched): \(pct(songs.filter(\.isCloud).count, n))")
print("location (file URL) present: \(pct(songs.filter { $0.location != nil }.count, n))")
print("drm protected: \(pct(songs.filter(\.isDRMProtected).count, n))")
print("purchased: \(pct(songs.filter(\.isPurchased).count, n))")
print("locationType: \(Dictionary(grouping: songs, by: { $0.locationType.rawValue }).mapValues(\.count).sorted { $0.key < $1.key })")
print("-- field fill (non-empty) --")
print("title \(pct(songs.filter { !$0.title.isEmpty }.count, n)) | artist \(pct(songs.filter { $0.artist?.name != nil }.count, n)) | album \(pct(songs.filter { $0.album.title != nil }.count, n)) | albumArtist \(pct(songs.filter { $0.album.albumArtist != nil }.count, n)) | genre \(pct(songs.filter { !$0.genre.isEmpty }.count, n))")
print("playCount>0 \(pct(songs.filter { $0.playCount > 0 }.count, n)) | lastPlayed \(pct(songs.filter { $0.lastPlayedDate != nil }.count, n)) | addedDate \(pct(songs.filter { $0.addedDate != nil }.count, n)) | releaseDate \(pct(songs.filter { $0.releaseDate != nil }.count, n)) | year>0 \(pct(songs.filter { $0.year > 0 }.count, n))")
print("rating>0 \(pct(songs.filter { $0.rating > 0 }.count, n)) | skipCount>0 \(pct(songs.filter { $0.skipCount > 0 }.count, n)) | totalTime>0 \(pct(songs.filter { $0.totalTime > 0 }.count, n)) | artwork \(pct(songs.filter(\.hasArtworkAvailable).count, n)) | lyrics? n/a in header")
print("trackNumber>0 \(pct(songs.filter { $0.trackNumber > 0 }.count, n)) | discNumber>0 \(pct(songs.filter { $0.album.discNumber > 0 }.count, n)) | composer \(pct(songs.filter { !$0.composer.isEmpty }.count, n)) | bpm>0 \(pct(songs.filter { $0.beatsPerMinute > 0 }.count, n)) | explicit(contentRating) \(pct(songs.filter { $0.contentRating != nil }.count, n))")

// Identifiers: what can match across sources?
print("\n== identifiers ==")
let pids = Set(songs.map { $0.persistentID.uint64Value })
print("unique persistentIDs: \(pids.count)/\(n)")
print("first 3 persistentIDs (compare across runs for stability): \(songs.prefix(3).map { String(format: "%016llX", $0.persistentID.uint64Value) })")
if let s = songs.first(where: \.isCloud) ?? songs.first {
    let keys = ["Persistent ID", "Store ID", "storeID", "Track ID", "ISRC", "Apple Music Catalog ID", "playbackStoreID", "Cloud Status", "Purchased Track ID"]
    print("valueForProperty probes on '\(s.title)': " + keys.map { "\($0)=\(s.value(forProperty: $0).map { "\($0)" } ?? "nil")" }.joined(separator: " | "))
}

// Aggregates the app would show
print("\n== aggregates ==")
var aggMs = ms {
    let artists = Set(songs.compactMap { $0.artist?.persistentID.uint64Value })
    let albums = Set(songs.map { $0.album.persistentID.uint64Value })
    print("artists \(artists.count) | albums \(albums.count)")
}
let top = songs.sorted { $0.playCount > $1.playCount }.prefix(5)
print("top played: \(top.map { "\($0.title) — \($0.artist?.name ?? "?") (\($0.playCount))" })")
print("aggregate time \(Int(aggMs)) ms")

// Playlists
print("\n== playlists ==")
let plKinds = Dictionary(grouping: playlists, by: { $0.kind.rawValue }).mapValues(\.count)
print("by kind (0=regular,1=smart,2=genius,3=folder,4=genius mix): \(plKinds.sorted { $0.key < $1.key })")
print("distinguished (system) playlists: \(playlists.filter { $0.distinguishedKind != .kindNone }.count) | visible \(playlists.filter(\.isVisible).count) | primary \(playlists.filter(\.isPrimary).count)")
let user = playlists.filter { $0.distinguishedKind == .kindNone && $0.kind == .regular }
print("user regular playlists \(user.count); largest: \(user.sorted { $0.items.count > $1.items.count }.prefix(3).map { "\($0.name)=\($0.items.count)" })")

// Memory
var info = mach_task_basic_info(); var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size / MemoryLayout<natural_t>.size)
_ = withUnsafeMutablePointer(to: &info) { $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count) } }
print("\nRSS \(info.resident_size / 1_048_576) MB")
