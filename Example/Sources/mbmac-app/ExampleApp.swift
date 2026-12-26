import AppKit
import MediaBridgeMac

// A window with a table of your songs. Run with `swift run mbmac-app` in the Example folder.
@main
@MainActor
final class App: NSObject, NSApplicationDelegate, NSTableViewDataSource {
    private var songs: [Song] = []
    private let table = NSTableView()
    private let window = NSWindow(
        contentRect: NSRect(x: 0, y: 0, width: 600, height: 400),
        styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false
    )

    static func main() {
        let app = NSApplication.shared
        let delegate = App()
        app.delegate = delegate
        app.setActivationPolicy(.regular)  // a bare executable has no bundle, so ask for a Dock icon
        app.run()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        for name in ["Title", "Artist"] {
            let column = NSTableColumn(identifier: .init(name))
            column.title = name
            column.width = 290
            column.isEditable = false
            table.addTableColumn(column)
        }
        table.dataSource = self

        let scroll = NSScrollView()
        scroll.documentView = table
        scroll.hasVerticalScroller = true
        window.contentView = scroll
        window.title = "Loading..."
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        Task {
            do {
                songs = try await MacMusicLibrary().fetch(.all.of(kinds: [.song]))
                window.title = "\(songs.count) songs"
                table.reloadData()
            } catch {
                window.title = "Could not read the Music library"
            }
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func numberOfRows(in tableView: NSTableView) -> Int { songs.count }

    func tableView(_ tableView: NSTableView, objectValueFor column: NSTableColumn?, row: Int) -> Any? {
        column?.title == "Artist" ? songs[row].artist : songs[row].title
    }
}
