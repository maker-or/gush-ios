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

    func testDoneSavesAndAwardsTheGemAutomatically() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-test-profile", UUID().uuidString,
                               "-screen", "firstday", "-dailyTalkGoal", "2"]
        app.launch()

        let talk = app.buttons["holdToTalk"]
        XCTAssertTrue(talk.waitForExistence(timeout: 6))
        talk.press(forDuration: 1.25)
        allowMicrophoneIfPrompted()

        let done = app.buttons["Done"]
        guard done.waitForExistence(timeout: 6) else {
            return XCTFail("The recorder did not open. \(app.debugDescription)")
        }
        let ready = NSPredicate(format: "enabled == true")
        let recording = XCTNSPredicateExpectation(predicate: ready, object: done)
        guard XCTWaiter.wait(for: [recording], timeout: 6) == .completed else {
            return XCTFail("The simulator microphone did not start")
        }
        done.tap()

        let ticket = app.descendants(matching: .any)["todaysSpots"]
        let credited = NSPredicate(format: "exists == true AND value == %@", "1 spot")
        let earned = XCTNSPredicateExpectation(predicate: credited, object: ticket)
        XCTAssertEqual(XCTWaiter.wait(for: [earned], timeout: 9), .completed)

        // XCTest's Home button doesn't background the app on a Duo simulator.
        // Switch to another app to exercise the real scene lifecycle on either display.
        let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        for _ in 0..<2 {
            settings.activate()
            XCTAssertTrue(app.wait(for: .runningBackground, timeout: 5) || app.state == .runningBackgroundSuspended)
            app.activate()
            XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
        }
        let profile = app.buttons["My profile"]
        XCTAssertTrue(profile.wait(for: \.isHittable, toEqual: true, timeout: 5))
        profile.tap()
        let report = app.buttons["performanceReportRow"]
        XCTAssertTrue(report.waitForExistence(timeout: 5))
        report.tap()
        let artwork = app.descendants(matching: .any)["performanceArtworkReady"].firstMatch
        XCTAssertTrue(artwork.waitForExistence(timeout: 5))
        XCTAssertTrue((artwork.value as? String)?.contains("of 1") == true, artwork.debugDescription)
    }
}
