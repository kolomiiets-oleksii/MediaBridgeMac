import AppKit
import MediaBridgeMac
import SwiftUI

// Run with `swift run mbmac-app` in the Example folder.
@main
struct ExampleApp: App {
    init() {
        // A bare executable has no app bundle: ask for a Dock icon and bring the window forward.
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    var body: some Scene {
        WindowGroup("MediaBridgeMac Example") { LibraryView() }
    }
}

struct LibraryView: View {
    @State private var library = MacMusicLibrary()
    @State private var playlists: [Playlist] = []
    @State private var selection: Playlist.ID?  // nil shows all songs
    @State private var search = ""
    @State private var songs: [Song] = []
    @State private var error: String?
    @State private var version = 0  // bumped on every library change

    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                Text("All songs").tag(Playlist.ID?.none)
                Section("Playlists") {
                    ForEach(playlists) { Text($0.name) }
                }
            }
            .navigationSplitViewColumnWidth(min: 180, ideal: 220)
        } detail: {
            List(songs) { song in
                HStack {
                    VStack(alignment: .leading) {
                        Text(song.title)
                        Text(song.artist ?? "Unknown artist").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(song.playCount) plays").foregroundStyle(.secondary).monospacedDigit()
                }
            }
            .overlay {
                if let error { Text(error).foregroundStyle(.secondary).padding() }
            }
            .navigationTitle("\(songs.count) songs")
            .searchable(text: $search, prompt: "Search all songs")
        }
        .frame(minWidth: 640, minHeight: 420)
        .task(id: Request(selection: selection, search: search, version: version)) { await load() }
        // The sidebar reloads only on a library change, not on every selection or keystroke.
        .task(id: version) {
            playlists = ((try? await library.playlists()) ?? []).filter { !$0.isSystem }
        }
        .task {
            for await _ in await library.changes() { version += 1 }
        }
    }

    private struct Request: Equatable {
        var selection: Playlist.ID?
        var search: String
        var version: Int
    }

    private func load() async {
        do {
            if search.isEmpty, let playlist = playlists.first(where: { $0.id == selection }) {
                songs = try await library.songs(in: playlist)
            } else {
                songs = try await library.fetch(.all.of(kinds: [.song]).matching(text: search))
            }
            error = nil
        } catch {
            self.error = "Could not read the Music library: \(error)"
        }
    }
}
