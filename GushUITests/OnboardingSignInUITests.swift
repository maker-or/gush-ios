import XCTest

@MainActor
final class OnboardingSignInUITests: XCTestCase {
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
