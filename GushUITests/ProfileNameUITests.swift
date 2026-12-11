import XCTest

@MainActor
final class ProfileNameUITests: XCTestCase {
    func testOnboardingNamePersistsAcrossRelaunch() {
        let app = XCUIApplication()
        let key = UUID().uuidString
        launch(app, screen: "yourName", profile: key)
        enter("Puji", in: app)
        app.buttons["that's me"].tap()
        XCTAssertTrue(app.buttons["next"].waitForExistence(timeout: 5))
        app.terminate()

        launch(app, screen: "profile", profile: key)
        assertName("Puji", in: app)
    }

    func testExistingProfileWithoutNameCanAddOneWithoutOnboarding() {
        let app = XCUIApplication()
        let key = UUID().uuidString
        launch(app, screen: "profile", profile: key)
        let addName = app.buttons["add your name"]
        XCTAssertTrue(addName.waitForExistence(timeout: 5))
        XCTAssertFalse(app.descendants(matching: .any)["savedProfileName"].exists)
        addName.tap()
        enter("Harshith", in: app)
        app.buttons["save name"].tap()
        assertName("Harshith", in: app)
        app.terminate()

        launch(app, screen: "profile", profile: key)
        assertName("Harshith", in: app)
    }

    private func launch(_ app: XCUIApplication, screen: String, profile: String) {
        app.launchArguments = ["-test-journal", "-test-profile", profile, "-screen", screen]
        app.launch()
    }

    private func enter(_ name: String, in app: XCUIApplication) {
        let field = app.textFields["profileNameInput"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5))
        field.typeText(name)
        XCTAssertEqual(field.value as? String, name)
    }

    private func assertName(_ name: String, in app: XCUIApplication) {
        let sticker = app.descendants(matching: .any)["savedProfileName"]
        XCTAssertTrue(sticker.waitForExistence(timeout: 5))
        XCTAssertEqual(sticker.label, name)
    }
}
