import XCTest

final class PipelineStarterUITests: XCTestCase {
    func testOpenStageDetailAndAbout() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITesting"]
        app.launch()

        XCTAssertTrue(app.navigationBars["Pipeline Starter"].waitForExistence(timeout: 20))
        XCTAssertTrue(app.staticTexts["progress-label"].waitForExistence(timeout: 5))

        app.buttons["about-button"].tap()
        let bundleID = app.staticTexts["about-bundle-id"]
        XCTAssertTrue(bundleID.waitForExistence(timeout: 5))
        XCTAssertFalse(bundleID.label.isEmpty)
        XCTAssertTrue(bundleID.label.contains("."))
        app.buttons["about-done"].tap()

        let testStage = app.descendants(matching: .any)["stage-test"]
        XCTAssertTrue(testStage.waitForExistence(timeout: 5))
        testStage.tap()

        let detailTitle = app.staticTexts["stage-detail-title"]
        XCTAssertTrue(detailTitle.waitForExistence(timeout: 5))
        XCTAssertEqual(detailTitle.label, "Test")
        XCTAssertTrue(app.buttons["step-test.unit"].waitForExistence(timeout: 5))
    }
}
