import XCTest

@MainActor
final class AppIconUITests: XCTestCase {
    func testContinueAppliesTheColorwayAndCanRestoreThePreviousIcon() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "icon"]
        app.launch()

        let selected = app.descendants(matching: .any)["selectedAppIcon"].firstMatch
        guard selected.waitForExistence(timeout: 5) else { return XCTFail("Icon picker didn't open") }
        let original = String(selected.label.dropFirst("Gush icon, ".count))
        let alternate = original == "lilac" ? "jelly" : "lilac"

        for color in [alternate, original] {
            app.buttons[color].tap()
            app.buttons["use this icon"].tap()
            let prompt = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.buttons["OK"].firstMatch
            if prompt.waitForExistence(timeout: 2) { prompt.tap() }
            let appPrompt = app.alerts.buttons["OK"].firstMatch
            if appPrompt.exists { appPrompt.tap() }
            XCTAssertFalse(app.alerts["Couldn’t change the app icon"].exists)
            app.terminate()
            app.launch()
            guard selected.waitForExistence(timeout: 5) else { return XCTFail("Icon picker didn't reopen") }
            XCTAssertEqual(selected.label, "Gush icon, \(color)")
        }
    }

    func testColorwaysPreviewWithoutChangingTheInstalledIcon() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "icon"]
        app.launch()

        let selected = app.descendants(matching: .any)["selectedAppIcon"].firstMatch
        XCTAssertTrue(selected.waitForExistence(timeout: 5))
        let startingIcon = selected.label
        for color in ["jelly", "coral", "amber", "sky", "lilac", "pink"] {
            app.buttons[color].tap()
            XCTAssertEqual(selected.label, "Gush icon, \(color)")
        }

        let preview = XCTAttachment(screenshot: app.screenshot())
        preview.name = "The jelly ring and the handwritten colorways"
        preview.lifetime = .keepAlways
        add(preview)
        app.terminate()
        app.launch()
        XCTAssertTrue(selected.waitForExistence(timeout: 5))
        XCTAssertEqual(selected.label, startingIcon)
    }
}
