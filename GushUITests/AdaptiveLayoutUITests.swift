import XCTest

/// Run in the current pose so the same checks cover a phone, either display and Split View.
@MainActor
final class AdaptiveLayoutUITests: XCTestCase {
    private func launch(_ screen: String, arguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-test-profile", UUID().uuidString, "-screen", screen] + arguments
        app.launch()
        return app
    }

    private func assertReachable(_ element: XCUIElement, in app: XCUIApplication,
                                 file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element.wait(for: \.isHittable, toEqual: true, timeout: 6),
                      element.debugDescription, file: file, line: line)
        // XCUIApplication can report the panel's native orientation on Duo. Controls have
        // window coordinates, including when the app occupies only one side of Split View.
        let window = app.windows.firstMatch.frame
        XCTAssertTrue(window.insetBy(dx: -1, dy: -1).contains(element.frame),
                      "\(element.label) at \(element.frame) outside \(window)", file: file, line: line)
    }

    func testHomeKeepsTheFirstRowAndRecordingControlsReachable() {
        let app = launch("queue")
        let first = app.buttons["daySticker-7"]
        let second = app.buttons["daySticker-6"]
        let talk = app.buttons["holdToTalk"]
        let tray = app.buttons["pendingStickerQueue"]
        for item in [first, second, talk, tray] { assertReachable(item, in: app) }
        XCTAssertEqual(first.frame.width, first.frame.height, accuracy: 2)
        let grid = app.scrollViews.containing(.button, identifier: "daySticker-7").firstMatch
        XCTAssertGreaterThanOrEqual(first.frame.minX - grid.frame.minX, 15)
        XCTAssertFalse(first.frame.intersects(second.frame))
        XCTAssertFalse(talk.frame.intersects(tray.frame))
        XCTAssertFalse(talk.frame.intersects(first.frame))
        let window = app.windows.firstMatch.frame
        if window.width > window.height {
            let ticket = app.descendants(matching: .any)["sheetDate"].firstMatch
            XCTAssertLessThan(ticket.frame.maxX, first.frame.minX)
        } else if window.width >= 600 {
            let fourth = app.buttons["daySticker-2"]
            assertReachable(fourth, in: app)
            XCTAssertEqual(fourth.frame.midY, first.frame.midY, accuracy: 2)
            XCTAssertGreaterThan(fourth.frame.minX, second.frame.maxX)
        }
        first.tap()
        let play = app.buttons["Play"]
        assertReachable(play, in: app)
        assertReachable(app.buttons["Close"], in: app)
        app.buttons["Close"].tap()
        assertReachable(first, in: app)
    }

    func testRecorderCanPauseAndResumeFromTheCurrentPose() {
        let app = launch("talk")
        let pause = app.buttons["Pause recording"]
        for control in [pause, app.buttons["Close"], app.buttons["Done"]] {
            assertReachable(control, in: app)
        }
        pause.tap()
        let resume = app.buttons["Resume recording"]
        assertReachable(resume, in: app)
        let clock = app.staticTexts["recordingClock"]
        XCTAssertTrue(clock.label.contains("paused"))
        resume.tap()
        assertReachable(pause, in: app)
        XCTAssertFalse(clock.label.contains("paused"))
    }

    func testDailyGoalKeepsContinueVisibleWithLargeText() {
        let app = launch("nudges", arguments: ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryXXXL"])
        let goal = app.buttons["5 recordings a day"]
        let proceed = app.buttons["continue"]
        assertReachable(goal, in: app)
        goal.tap()
        XCTAssertTrue(goal.isSelected)
        assertReachable(proceed, in: app)
        XCTAssertGreaterThanOrEqual(proceed.frame.minY, goal.frame.maxY)
        XCTAssertGreaterThanOrEqual(app.windows.firstMatch.frame.maxY - proceed.frame.maxY, 12)
    }

    func testTrayAndMicrophoneHaveRoomAtAccessibilityTextSizes() {
        let app = launch("queue", arguments: ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXL"])
        let talk = app.buttons["holdToTalk"]
        let tray = app.buttons["pendingStickerQueue"]
        let streak = app.descendants(matching: .any)["collectibleCount"].firstMatch
        for element in [talk, tray, streak] { assertReachable(element, in: app) }
        XCTAssertFalse(talk.frame.intersects(tray.frame))
        XCTAssertFalse(talk.frame.intersects(streak.frame))
        XCTAssertFalse(tray.frame.intersects(streak.frame))
        let peel = tray.staticTexts["stickerQueueTime"]
        XCTAssertEqual(peel.label, "Peel")
        XCTAssertLessThan(peel.frame.height, peel.frame.width, "The action should fit on one line")
    }

    func testArchivedMomentReturnsToItsDay() {
        let app = launch("life-moment")
        assertReachable(app.buttons["Play"], in: app)
        app.buttons["Close"].tap()
        let first = app.buttons["archiveMoment-0"]
        assertReachable(first, in: app)
        let selected = app.staticTexts["archiveDay"].label
        first.tap()
        assertReachable(app.buttons["Play"], in: app)
        app.buttons["Close"].tap()
        assertReachable(first, in: app)
        XCTAssertEqual(app.staticTexts["archiveDay"].label, selected)
    }
}
