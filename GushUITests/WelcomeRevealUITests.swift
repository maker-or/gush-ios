import XCTest

@MainActor
final class WelcomeRevealUITests: XCTestCase {
    func testFirstRecordingShowsStickerThenGemThenPlans() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-test-profile", UUID().uuidString, "-screen", "moment", "-dailyTalkGoal", "2"]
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
        // Leave time to check playback even when a first-launch prompt delayed capture.
        let sample = app.staticTexts.matching(NSPredicate(format: "label MATCHES %@", "0:(0[3-9]|[1-5][0-9])")).firstMatch
        XCTAssertTrue(sample.waitForExistence(timeout: 6))
        done.tap()

        let plans = app.buttons["start my free week"]
        XCTAssertTrue(app.descendants(matching: .any)["taking that in"].waitForExistence(timeout: 3), "Done shows the loader while it saves")
        XCTAssertFalse(app.descendants(matching: .any)["selectedAppIcon"].exists, "The icon is chosen in Profile, not in the welcome")

        let back = app.descendants(matching: .any)["A new sticker, face down"]
        XCTAssertTrue(back.waitForExistence(timeout: 10), "Done saves and goes straight on to the reveal, without a countdown")
        XCTAssertFalse(app.staticTexts["First try sticker"].exists)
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
        let reward = app.descendants(matching: .any)["welcomeGemReveal"]
        XCTAssertTrue(reward.waitForExistence(timeout: 6))
        XCTAssertEqual(reward.label, "your first Spot")
        XCTAssertFalse(plans.exists)
        // once the Gem lands, the coach marks walk the ticket, the sticker and the mic before plans
        let next = app.buttons["next"]
        XCTAssertTrue(next.waitForExistence(timeout: 9), "The tour waits for the Gem to land")
        XCTAssertFalse(plans.exists)
        next.tap()
        XCTAssertTrue(next.waitForExistence(timeout: 3))
        next.tap()
        let gotIt = app.buttons["got it"]
        XCTAssertTrue(gotIt.waitForExistence(timeout: 3))
        XCTAssertFalse(plans.exists)
        gotIt.tap()
        XCTAssertTrue(plans.waitForExistence(timeout: 5), "Plans follow the tour")
        app.buttons["Close"].tap()
        XCTAssertTrue(sticker.waitForExistence(timeout: 5))
        let ticket = app.descendants(matching: .any)["todaysSpots"]
        XCTAssertTrue(ticket.label.hasSuffix("1 of 2 spots."), ticket.label)
        XCTAssertEqual(ticket.value as? String, "1 spot")
        XCTAssertFalse(plans.exists)

        sticker.tap()
        let play = app.buttons["Play"]
        XCTAssertTrue(play.waitForExistence(timeout: 5))
        play.tap()
        let pause = app.buttons["Pause"]
        XCTAssertTrue(pause.waitForExistence(timeout: 3), "The saved audio opens and starts playing")
        pause.tap()
        XCTAssertTrue(play.waitForExistence(timeout: 3))
    }
}
