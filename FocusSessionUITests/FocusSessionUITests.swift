import XCTest

final class FocusSessionUITests: XCTestCase {
    @MainActor
    func testStartWithoutEnteringAGoal() {
        let app = XCUIApplication()
        app.launch()
        if app.buttons["End Session"].exists { app.buttons["End Session"].tap() }
        XCTAssertTrue(app.staticTexts["BlockScreen"].exists)
        app.buttons["startSession"].tap()
        XCTAssertTrue(app.staticTexts["Focus session"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["BlockScreen"].exists)
        XCTAssertTrue(app.staticTexts["Timer only"].exists)
        XCTAssertTrue(app.staticTexts["countdown"].exists)
        app.buttons["End Session"].tap()
    }

    @MainActor
    func testStartRestoreAndEnd() {
        let app = XCUIApplication()
        app.launch()
        if app.buttons["End Session"].exists { app.buttons["End Session"].tap() }
        XCTAssertTrue(app.staticTexts["BlockScreen"].exists)
        let start = app.buttons["startSession"]
        let slider = app.sliders["Session duration"]
        slider.adjust(toNormalizedSliderPosition: 0)
        XCTAssertEqual(slider.value as? String, "5 minutes")
        let goal = app.textFields["What do you want to focus on?"]
        goal.tap()
        goal.typeText("Read a chapter\n")
        start.tap()
        XCTAssertTrue(app.staticTexts["Read a chapter"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["countdown"].exists)

        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["Read a chapter"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["countdown"].exists)
        app.buttons["End Session"].tap()
        XCTAssertTrue(app.staticTexts["Ready to begin"].waitForExistence(timeout: 5))
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["startSession"].waitForExistence(timeout: 5))
    }
}
