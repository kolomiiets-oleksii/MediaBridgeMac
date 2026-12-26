/// Errors thrown by `MacMusicLibrary`.
public enum MacMusicLibraryError: Error, Sendable, Equatable {
    /// The Music library could not be opened (Music not set up, framework refused).
    case libraryUnavailable(String)
}
