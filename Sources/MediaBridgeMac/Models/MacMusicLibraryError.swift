/// Errors thrown by `MacMusicLibrary`.
///
/// ```swift
/// do {
///     _ = try await library.fetch()
/// } catch .accessDenied {
///     print("Allow access in System Settings > Privacy & Security > Media & Apple Music")
/// } catch {
///     print("Could not read the Music library: \(error)")
/// }
/// ```
public enum MacMusicLibraryError: Error, Sendable, Equatable {
    /// The person did not allow access to the Music library. macOS does not ask again;
    /// they can change it in System Settings > Privacy & Security > Media & Apple Music.
    case accessDenied
    /// The Music library could not be opened. In an app, first check that the Info.plist
    /// has `NSAppleMusicUsageDescription`: without it macOS refuses access.
    case libraryUnavailable(String)
}
