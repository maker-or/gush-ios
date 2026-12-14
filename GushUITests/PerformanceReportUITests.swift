import XCTest

@MainActor
final class PerformanceReportUITests: XCTestCase {
    func testIndividualRequestShowsPrewarmingResponseAndRetry() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-test-profile", UUID().uuidString, "-screen", "profile"]
        app.launchEnvironment["GUSH_TEST_STICKER_REQUEST"] = """
        {"outcome":"personalized","resumed":false,"totalMS":1250,"stagesMS":{
          "prewarmCall":12,"prewarmLead":3000,"transcription":240,"transcriptSave":18,"modelResponse":480,"modelRetry":320}}
        """
        app.launch()
        let report = app.buttons["performanceReportRow"]
        XCTAssertTrue(report.waitForExistence(timeout: 8))
        report.tap()
        let requests = app.buttons["performanceRequestsRow"]
        XCTAssertTrue(requests.waitForExistence(timeout: 5))
        requests.tap()
        XCTAssertTrue(app.navigationBars["sticker requests"].waitForExistence(timeout: 5))
        for (stage, expected) in [("prewarmCall", "12 ms"), ("prewarmLead", "3 s"), ("transcription", "240 ms"),
                                  ("transcriptSave", "18 ms"), ("modelResponse", "480 ms"), ("modelRetry", "320 ms")] {
            let field = app.descendants(matching: .any)["request-0-\(stage)"].firstMatch
            XCTAssertTrue(field.waitForExistence(timeout: 3))
            XCTAssertEqual(field.value as? String, expected)
        }
        XCTAssertFalse(app.descendants(matching: .any)["request-0-thermalWait"].firstMatch.exists)
    }

    func testReportSurvivesRelaunchAndClearsIndependently() {
        let app = XCUIApplication()
        let profile = UUID().uuidString
        let arguments = ["-test-journal", "-test-profile", profile, "-gushShowTestData", "NO"]
        app.launchArguments = arguments + ["-test-sticker-load", "-screen", "firstday"]
        app.launch()

        let sheet = app.scrollViews.firstMatch
        XCTAssertTrue(sheet.buttons["daySticker-1419"].waitForExistence(timeout: 10))
        sheet.swipeUp(velocity: .fast)
        app.buttons["My profile"].tap()
        let row = app.buttons["performanceReportRow"]
        let share = app.buttons["sharePerformanceReport"]
        let motion = app.descendants(matching: .any)["performanceAnimation-homeScrollWith12OrMore"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()
        XCTAssertTrue(share.waitForExistence(timeout: 5))
        XCTAssertTrue(motion.waitForExistence(timeout: 5))
        XCTAssertTrue(motion.label.contains("12+ stickers"))
        app.terminate()

        app.launchArguments = arguments + ["-screen", "profile"]
        app.launch()
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()
        XCTAssertTrue(motion.waitForExistence(timeout: 5))
        let clear = app.buttons["clearPerformanceReport"]
        let measurements = app.descendants(matching: .any)["performanceMeasurements"].firstMatch
        XCTAssertTrue(measurements.waitForExistence(timeout: 5))
        for _ in 0..<5 where !clear.isHittable { measurements.swipeUp() }
        XCTAssertTrue(clear.isHittable)
        XCTAssertTrue(app.staticTexts["performanceDailyPending"].exists)
        clear.tap()
        let confirm = app.buttons["clear measurements"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 4))
        confirm.tap()
        XCTAssertTrue(motion.waitForNonExistence(timeout: 5))

        app.terminate()
        app.launch()
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()
        XCTAssertTrue(share.waitForExistence(timeout: 5))
        XCTAssertFalse(motion.exists)
    }
}
