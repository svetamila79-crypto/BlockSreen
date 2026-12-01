import XCTest

final class FocusSessionUITests: XCTestCase {
    @MainActor
    func testDefaultDurationAppliesAndPersists() {
        let app = XCUIApplication()
        app.launch()
        if app.buttons["End Session"].exists { app.buttons["End Session"].tap() }
        app.sliders["Session duration"].adjust(toNormalizedSliderPosition: 1)
        app.buttons["Settings"].tap()
        let preference = app.sliders["Default focus duration"]
        preference.adjust(toNormalizedSliderPosition: 1)
        preference.adjust(toNormalizedSliderPosition: 0)
        XCTAssertEqual(preference.value as? String, "5 minutes")
        app.buttons["Done"].tap()
        let duration = app.sliders["Session duration"]
        XCTAssertEqual(duration.value as? String, "5 minutes")
        duration.adjust(toNormalizedSliderPosition: 1)
        app.terminate()
        app.launch()
        XCTAssertEqual(duration.value as? String, "5 minutes")
    }

    @MainActor
    func testSettingsLinkAtBottomOpensAndReturns() {
        let app = XCUIApplication()
        app.launch()
        if app.buttons["End Session"].exists { app.buttons["End Session"].tap() }
        let settings = app.buttons["Settings"]
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        XCTAssertGreaterThan(settings.frame.midY, app.frame.height * 0.8)
        settings.tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
        app.buttons["Done"].tap()
        XCTAssertTrue(app.buttons["startSession"].waitForExistence(timeout: 5))

        app.buttons["startSession"].tap()
        XCTAssertTrue(app.staticTexts["countdown"].waitForExistence(timeout: 5))
        XCTAssertGreaterThan(settings.frame.midY, app.frame.height * 0.8)
        settings.tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
        app.buttons["Done"].tap()
        XCTAssertTrue(app.staticTexts["countdown"].waitForExistence(timeout: 5))
        app.buttons["End Session"].tap()
    }

    @MainActor
    func testStartWithoutEnteringAGoal() {
        let app = XCUIApplication()
        app.launch()
        if app.buttons["End Session"].exists { app.buttons["End Session"].tap() }
        XCTAssertTrue(app.staticTexts["BlockScreen"].exists)
        app.buttons["startSession"].tap()
        XCTAssertTrue(app.staticTexts["Focus session"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["BlockScreen"].exists)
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
        let goal = app.textFields["What do you want to focus on?"]
        goal.tap()
        app.typeText("Read a chapter\n")
        XCTAssertEqual(goal.value as? String, "Read a chapter")
        let slider = app.sliders["Session duration"]
        slider.adjust(toNormalizedSliderPosition: 0)
        XCTAssertEqual(slider.value as? String, "5 minutes")
        start.tap()
        XCTAssertTrue(app.staticTexts["Read a chapter"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["countdown"].exists)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Active focus timer"
        screenshot.lifetime = .keepAlways
        add(screenshot)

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

    @MainActor
    func testTappingGoalLabelAcceptsTyping() {
        let app = XCUIApplication()
        app.launch()
        if app.buttons["End Session"].exists { app.buttons["End Session"].tap() }
        app.staticTexts["Focus goal (optional)"].tap()
        app.typeText("Plan tomorrow")
        XCTAssertEqual(app.textFields["What do you want to focus on?"].value as? String, "Plan tomorrow")
    }
}
