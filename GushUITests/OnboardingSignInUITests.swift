import XCTest

@MainActor
final class OnboardingSignInUITests: XCTestCase {
    func testSkipWelcomeAndContinueThroughPrivacy() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "onboarding"]
        app.launch()
        let skip = app.buttons["skip"]
        if skip.waitForExistence(timeout: 4) { skip.tap() }
        let begin = app.buttons["let's begin"]
        XCTAssertTrue(begin.waitForExistence(timeout: 5))
        begin.tap()
        let proceed = app.buttons["continue"]
        XCTAssertTrue(proceed.waitForExistence(timeout: 5))
        proceed.tap()
        XCTAssertTrue(app.textFields["profileNameInput"].waitForExistence(timeout: 5))
    }

    func testFilmFinishesOnWelcomePoster() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "onboarding"]
        app.launch()
        let play = app.buttons["tap to continue"]
        if !play.waitForExistence(timeout: 5) {
            XCTAssertTrue(app.buttons["let's begin"].exists)
            throw XCTSkip("Motion accessibility settings bypass the film.")
        }
        play.tap()
        XCTAssertTrue(play.waitForNonExistence(timeout: 3))
        XCTAssertTrue(app.buttons["skip"].exists)
        XCTAssertTrue(app.buttons["let's begin"].waitForExistence(timeout: 35))
        XCTAssertFalse(app.buttons["skip"].exists)
    }

    func testPrivacySheetKeepsContinueVisible() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "promise"]
        app.launch()

        let begin = app.buttons["let's begin"]
        XCTAssertTrue(begin.waitForExistence(timeout: 5))
        begin.tap()
        XCTAssertTrue(app.staticTexts["yours, and only yours."].waitForExistence(timeout: 5))
        let proceed = app.buttons["continue"]
        XCTAssertTrue(proceed.waitForExistence(timeout: 5))
        XCTAssertTrue(proceed.isHittable)

        let frame = XCTAttachment(screenshot: app.screenshot())
        frame.name = "On-device privacy sheet"
        frame.lifetime = .keepAlways
        add(frame)
    }
}
