import XCTest

@MainActor
final class WelcomeRevealUITests: XCTestCase {
    func testFirstRecordingGoesThroughSetupAndPlacementBeforeThePlansSheet() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-test-profile", UUID().uuidString, "-screen", "moment", "-dailyTalkGoal", "1"]
        app.launch()

        let talk = app.buttons["welcomeHoldToTalk"]
        XCTAssertTrue(talk.waitForExistence(timeout: 5))
        talk.press(forDuration: 1.22)
        allowMicrophoneIfPrompted()
        let done = app.buttons["Done"]
        XCTAssertTrue(done.waitForExistence(timeout: 6))
        let recording = NSPredicate(format: "enabled == true")
        let started = XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: recording, object: done)], timeout: 5)
        guard started == .completed else { return XCTFail("The simulator microphone did not start") }
        done.tap()

        let mood = app.buttons["this one"]
        XCTAssertTrue(mood.waitForExistence(timeout: 6))
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.33, dy: 0.73))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.62, dy: 0.75))
        start.press(forDuration: 0.1, thenDragTo: end)
        XCTAssertTrue(mood.isEnabled)
        mood.tap()

        let proceed = app.buttons["continue"]
        let plans = app.buttons["start my free week"]
        XCTAssertTrue(app.buttons["Sky"].waitForExistence(timeout: 7), "Mood goes directly to backgrounds")
        XCTAssertFalse(app.staticTexts["First try sticker"].exists)
        XCTAssertFalse(plans.exists)
        proceed.tap()
        XCTAssertTrue(app.descendants(matching: .any)["selectedAppIcon"].waitForExistence(timeout: 5))
        XCTAssertFalse(plans.exists)
        proceed.tap()

        let back = app.descendants(matching: .any)["A new sticker, face down"]
        XCTAssertTrue(back.waitForExistence(timeout: 10), "The saved onboarding note is ready without a countdown")
        XCTAssertFalse(plans.exists)
        back.tap()
        let front = app.descendants(matching: .any)["Your sticker, on its backing paper"]
        XCTAssertTrue(front.waitForExistence(timeout: 5))
        XCTAssertFalse(plans.exists)
        let corner = front.coordinate(withNormalizedOffset: CGVector(dx: 0.77, dy: 0.77))
        let landing = front.coordinate(withNormalizedOffset: CGVector(dx: 0.12, dy: 0.19))
        corner.press(forDuration: 0.08, thenDragTo: landing, withVelocity: .slow, thenHoldForDuration: 0.25)

        let sticker = app.buttons["daySticker-1000"]
        XCTAssertTrue(sticker.waitForExistence(timeout: 8), "The newly revealed sticker lands on Home")
        XCTAssertFalse(plans.exists, "Give the user a moment to see the sticker on Home")
        XCTAssertTrue(plans.waitForExistence(timeout: 8), "The plans sheet appears only after placement")
        app.buttons["Close"].tap()
        XCTAssertTrue(sticker.waitForExistence(timeout: 5))
        let ticket = app.descendants(matching: .any)["sheetDate"]
        XCTAssertTrue(ticket.label.hasPrefix("Golden Ticket for "))
        XCTAssertTrue(ticket.label.contains("commitment kept at"))
        XCTAssertFalse(plans.exists)
    }
}
