import XCTest

/// Walks through a full focus round the way a person would.
/// Runs at demo speed, so a 5-minute round takes 5 seconds.
final class FocusRoundUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testFullFocusRound() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()

        // 1. Maple's intro.
        let introButton = app.buttons["Let's focus together"]
        XCTAssertTrue(introButton.waitForExistence(timeout: 10), "Intro screen did not appear")
        snap(app, "1-intro")
        introButton.tap()

        // 2. Type a task and break it into tiny steps.
        let taskField = app.textFields.firstMatch
        XCTAssertTrue(taskField.waitForExistence(timeout: 5), "Task field missing")
        taskField.tap()
        taskField.typeText("Write my essay intro\n")
        app.buttons["Break it into tiny steps"].tap()
        let firstStep = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS[c] %@", "my essay intro")).firstMatch
        XCTAssertTrue(firstStep.waitForExistence(timeout: 3), "Tiny steps were not created")

        // 3. Pick a 5-minute round and start.
        app.buttons["5 minutes"].tap()
        snap(app, "2-setup")
        app.buttons["Start focusing with Maple"].tap()
        XCTAssertTrue(app.buttons["Pause"].waitForExistence(timeout: 5), "Round did not start")
        snap(app, "3-focusing")

        // 4. Tick off the current step, then drift off and come back.
        app.buttons["Done"].tap()
        app.buttons["I drifted off"].tap()
        snap(app, "4-drifted")

        // 5. The round ends and the reward sheet shows.
        let breakButton = app.buttons["Take a 5-minute break"]
        XCTAssertTrue(breakButton.waitForExistence(timeout: 20), "Reward sheet did not appear")
        XCTAssertTrue(app.staticTexts["You and Maple focused for 5 minutes!"].exists)
        snap(app, "5-complete")

        // 6. Take the break; it ends and the setup screen comes back.
        breakButton.tap()
        XCTAssertTrue(app.buttons["End"].waitForExistence(timeout: 5), "Break did not start")
        snap(app, "6-break")
        XCTAssertTrue(app.buttons["Start focusing with Maple"].waitForExistence(timeout: 20), "Break did not end")

        // 7. The round shows up in Journey.
        let journeyTab = app.tabBars.buttons["Journey"].exists ? app.tabBars.buttons["Journey"] : app.buttons["Journey"].firstMatch
        journeyTab.tap()
        let minutesToday = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@ AND label CONTAINS[c] %@", "5", "min today")).firstMatch
        XCTAssertTrue(minutesToday.waitForExistence(timeout: 5), "Journey does not show 5 minutes today")
        snap(app, "7-journey")
    }

    /// Starts a round, leaves the app and captures the Lock Screen timer in the Dynamic Island.
    @MainActor
    func testLockScreenTimerShowsDuringRound() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()

        let introButton = app.buttons["Let's focus together"]
        XCTAssertTrue(introButton.waitForExistence(timeout: 10), "Intro screen did not appear")
        introButton.tap()
        app.buttons["Break it into tiny steps"].tap()
        app.buttons["45 minutes"].tap()
        app.buttons["Start focusing with Maple"].tap()
        XCTAssertTrue(app.buttons["Pause"].waitForExistence(timeout: 5), "Round did not start")

        XCUIDevice.shared.press(.home)
        sleep(3)
        snap(XCUIScreen.main, "8-dynamic-island")

        app.activate()
        XCTAssertTrue(app.buttons["End"].waitForExistence(timeout: 5))
        app.buttons["End"].tap()
    }

    /// Finishes a round, then checks the widgets show it, using the app's debug widget gallery.
    @MainActor
    func testWidgetsShowTodaysFocus() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()

        let introButton = app.buttons["Let's focus together"]
        XCTAssertTrue(introButton.waitForExistence(timeout: 10), "Intro screen did not appear")
        introButton.tap()
        app.buttons["5 minutes"].tap()
        app.buttons["Start focusing with Maple"].tap()
        XCTAssertTrue(app.buttons["Take a 5-minute break"].waitForExistence(timeout: 20), "Round did not finish")
        app.terminate()

        let gallery = XCUIApplication()
        gallery.launchArguments = ["-widgetGallery"]
        gallery.launch()
        XCTAssertTrue(gallery.staticTexts["Widget gallery"].waitForExistence(timeout: 10), "Widget gallery did not open")
        XCTAssertTrue(gallery.staticTexts["Showing the data the app saved for widgets."].exists,
                      "The app did not save data for the widgets")
        XCTAssertTrue(gallery.staticTexts["5"].exists, "Widgets do not show 5 minutes today")
        XCTAssertTrue(gallery.staticTexts["1 round with Maple"].exists, "Widgets do not show 1 round")
        snap(gallery, "9-widgets")
    }

    /// The Room tab lists Maple and the two friends, with Restore purchases.
    /// (Buying is covered by StoreTests, which control the test App Store directly.)
    @MainActor
    func testRoomListsFriends() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let introButton = app.buttons["Let's focus together"]
        XCTAssertTrue(introButton.waitForExistence(timeout: 10), "Intro screen did not appear")
        introButton.tap()

        let roomTab = app.tabBars.buttons["Room"].exists ? app.tabBars.buttons["Room"] : app.buttons["Room"].firstMatch
        roomTab.tap()
        XCTAssertTrue(app.staticTexts["Pip the hedgehog"].waitForExistence(timeout: 5), "Pip is not listed")
        XCTAssertTrue(app.staticTexts["Miso the cat"].exists, "Miso is not listed")
        XCTAssertTrue(app.staticTexts["Maple is with you"].exists, "Maple should be the companion at first")
        XCTAssertTrue(app.buttons["Restore purchases"].exists, "Restore purchases is missing")
        snap(app, "10-room")
    }

    /// Saves a screenshot in the test results, and to SCREENSHOT_DIR when it is set.
    @MainActor
    private func snap(_ source: XCUIScreenshotProviding, _ name: String) {
        let shot = source.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        if let dir = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] {
            try? shot.pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("\(name).png"))
        }
    }
}
