import XCTest

@MainActor
final class HoldToTalkUITests: XCTestCase {
    func testCancelledHoldAndRepeatedRecordingPresentation() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "firstday"]
        app.launch()

        let talk = app.buttons["holdToTalk"]
        let close = app.buttons["Close"]
        XCTAssertTrue(talk.waitForExistence(timeout: 5))
        talk.press(forDuration: 0.75)
        XCTAssertFalse(close.waitForExistence(timeout: 1), "A release before the hold completes should not open Talk")

        for attempt in 1...5 {
            talk.press(forDuration: 1.2)
            if attempt == 1 { allowMicrophoneIfPrompted() }
            XCTAssertTrue(close.waitForExistence(timeout: 2), "Hold \(attempt) should present Talk promptly")
            close.tap()
            XCTAssertTrue(talk.waitForExistence(timeout: 3))
        }
    }
}
