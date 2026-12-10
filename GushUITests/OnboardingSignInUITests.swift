import XCTest

@MainActor
final class OnboardingSignInUITests: XCTestCase {
    func testPrivacySheetKeepsTheAppleButtonVisible() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "promise"]
        app.launch()

        let begin = app.buttons["let's begin"]
        XCTAssertTrue(begin.waitForExistence(timeout: 5))
        begin.tap()
        XCTAssertTrue(app.staticTexts["yours, and only yours."].waitForExistence(timeout: 5))
        let apple = app.buttons["Continue with Apple"]
        XCTAssertTrue(apple.waitForExistence(timeout: 5))
        XCTAssertTrue(apple.isHittable)

        let frame = XCTAttachment(screenshot: app.screenshot())
        frame.name = "Privacy illustration on the sign-in sheet"
        frame.lifetime = .keepAlways
        add(frame)
    }
}
