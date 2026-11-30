import XCTest

final class FocusSessionUITests: XCTestCase {
    @MainActor
    func testStartWithoutEnteringAGoal() {
        let app = XCUIApplication()
        app.launch()
        if app.buttons["End Session"].exists { app.buttons["End Session"].tap() }
        app.buttons["newSession"].tap()
        app.buttons["startSession"].tap()
        XCTAssertTrue(app.staticTexts["Focus session"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["countdown"].exists)
        app.buttons["End Session"].tap()
    }

    @MainActor
    func testStartRestoreAndEnd() {
        let app = XCUIApplication()
        app.launch()
        if app.buttons["End Session"].exists { app.buttons["End Session"].tap() }
        app.buttons["newSession"].tap()
        let start = app.buttons["startSession"]
        let slider = app.sliders["Session duration"]
        slider.adjust(toNormalizedSliderPosition: 0)
        XCTAssertTrue(app.staticTexts["5 minutes"].exists)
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
        XCTAssertTrue(app.buttons["newSession"].waitForExistence(timeout: 5))
    }
}
