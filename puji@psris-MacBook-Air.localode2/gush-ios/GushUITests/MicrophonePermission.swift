import XCTest

@MainActor
extension XCTestCase {
    /// Waiting on an app control does not dispatch XCTest's UI interruption monitors.
    func allowMicrophoneIfPrompted() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let prompt = springboard.alerts.containing(NSPredicate(format: "label CONTAINS[c] %@", "microphone")).firstMatch
        guard prompt.waitForExistence(timeout: 4) else { return }
        let allow = prompt.buttons["Allow"].firstMatch
        if allow.exists { allow.tap() }
        else { prompt.buttons["OK"].firstMatch.tap() }
    }
}
