/// Errors thrown by `MacMusicLibrary`.
///
/// ```swift
/// do {
///     _ = try await library.fetch()
/// } catch {
///     print("Could not read the Music library: \(error)")
/// }
/// ```
public enum MacMusicLibraryError: Error, Sendable, Equatable {
    /// The Music library could not be opened. In an app, first check that the Info.plist
    /// has `NSAppleMusicUsageDescription`: without it macOS refuses access.
    case libraryUnavailable(String)
}
