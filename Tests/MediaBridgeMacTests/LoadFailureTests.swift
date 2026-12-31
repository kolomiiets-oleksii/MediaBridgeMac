import Testing

@testable import MediaBridgeMac

/// macOS gives the same error for a refusal and for a missing Info.plist key.
@Suite struct LoadFailureTests {
    @Test func refusedPermissionIsAccessDenied() {
        #expect(ITLibraryEngine.failure("x", permission: .denied, hasUsageDescription: true) == .accessDenied)
        #expect(ITLibraryEngine.failure("x", permission: .restricted, hasUsageDescription: true) == .accessDenied)
    }

    @Test func missingKeyIsNamedInTheMessage() throws {
        let error = ITLibraryEngine.failure("x", permission: .notDetermined, hasUsageDescription: false)
        guard case .libraryUnavailable(let message) = error else {
            Issue.record("expected libraryUnavailable, got \(error)")
            return
        }
        #expect(message.contains("NSAppleMusicUsageDescription"))
        #expect(message.contains("x"))
    }

    @Test func otherFailuresKeepTheirMessage() {
        #expect(
            ITLibraryEngine.failure("x", permission: .authorized, hasUsageDescription: false)
                == .libraryUnavailable("x"))
        #expect(
            ITLibraryEngine.failure("x", permission: .notDetermined, hasUsageDescription: true)
                == .libraryUnavailable("x"))
    }
}
