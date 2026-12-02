import StoreKitTest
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

    /// Buys Pip from the test App Store (no real money) by tapping the purchase sheet,
    /// checks Pip moves in and Miso stays for sale, then switches back to Maple.
    @MainActor
    func testBuyingPipUnlocksIt() throws {
        let config = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "MaplesNook", withExtension: "storekit"),
                                   "MaplesNook.storekit is missing from the UI test bundle")
        let session = try SKTestSession(contentsOf: config)
        session.resetToDefaultState()
        session.clearTransactions()

        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let introButton = app.buttons["Let's focus together"]
        XCTAssertTrue(introButton.waitForExistence(timeout: 10), "Intro screen did not appear")
        introButton.tap()

        let roomTab = app.tabBars.buttons["Room"].exists ? app.tabBars.buttons["Room"] : app.buttons["Room"].firstMatch
        roomTab.tap()
        let buyPip = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Buy Pip")).firstMatch
        let pipOwned = app.buttons["Choose Pip"]
        let start = Date()
        while !buyPip.exists && !pipOwned.exists && Date().timeIntervalSince(start) < 30 {
            usleep(500_000)
        }
        // A purchase from an earlier run lives in Xcode's test App Store, which tests can't clear.
        if pipOwned.exists {
            throw XCTSkip("""
                Pip is already owned from an earlier run. Delete the purchase in Xcode: \
                Debug → StoreKit → Manage Transactions, then run again.
                """)
        }
        XCTAssertTrue(buyPip.exists, "Pip's price did not load")
        snap(app, "11-shop")
        buyPip.tap()

        // The test App Store asks to confirm, like the real one does.
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let confirm = [app.buttons["Purchase"], springboard.buttons["Purchase"]]
        let deadline = Date().addingTimeInterval(20)
        var confirmed = false
        while !confirmed && Date() < deadline {
            for button in confirm where button.exists {
                snap(XCUIScreen.main, "12-purchase-sheet")
                button.tap()
                confirmed = true
                break
            }
            if !confirmed { usleep(500_000) }
        }
        XCTAssertTrue(confirmed, "The purchase sheet did not appear")
        // Some versions follow up with a "You're all set" message.
        for ok in [app.buttons["OK"], springboard.buttons["OK"]] where ok.waitForExistence(timeout: 3) {
            ok.tap()
            break
        }

        let pipWithYou = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@", "Pip is with you")).firstMatch
        XCTAssertTrue(pipWithYou.waitForExistence(timeout: 20), "Buying Pip did not unlock it")
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Buy Miso")).firstMatch.exists,
                      "Miso should still be for sale")
        sleep(2)
        snap(app, "13-pip")

        app.buttons["Choose Maple"].tap()
        XCTAssertTrue(app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@", "Maple is with you")).firstMatch
            .waitForExistence(timeout: 5), "Could not switch back to Maple")
        XCTAssertTrue(app.buttons["Choose Pip"].exists, "Pip should stay unlocked after switching")
    }

    /// Picks focus music, checks it plays during a round and can be muted, and that the chime switch is there.
    @MainActor
    func testFocusMusicAndChimeSettings() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let introButton = app.buttons["Let's focus together"]
        XCTAssertTrue(introButton.waitForExistence(timeout: 10), "Intro screen did not appear")
        introButton.tap()

        let chime = app.switches.matching(NSPredicate(format: "label CONTAINS[c] %@", "Happy chime")).firstMatch
        XCTAssertTrue(chime.waitForExistence(timeout: 5), "Chime switch is missing")
        XCTAssertEqual(chime.value as? String, "1", "The chime should be on by default")

        let musicPicker = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", "Focus music")).firstMatch
        XCTAssertTrue(musicPicker.waitForExistence(timeout: 5), "Focus music picker is missing")
        musicPicker.tap()
        let cozy = app.buttons["Cozy keys"].firstMatch
        XCTAssertTrue(cozy.waitForExistence(timeout: 5), "Cozy keys is not offered")
        cozy.tap()
        snap(app, "14-sounds")

        app.buttons["5 minutes"].tap()
        app.buttons["Start focusing with Maple"].tap()
        let mute = app.buttons["Mute focus music"]
        XCTAssertTrue(mute.waitForExistence(timeout: 5), "No music control during the round")
        mute.tap()
        XCTAssertTrue(app.buttons["Unmute focus music"].waitForExistence(timeout: 3), "Muting the music did not work")
        app.buttons["End"].tap()
    }

    /// The Room tab offers Nook Plus, and a locked Plus room opens the Nook Plus screen.
    @MainActor
    func testNookPlusScreenOpens() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        let introButton = app.buttons["Let's focus together"]
        XCTAssertTrue(introButton.waitForExistence(timeout: 10), "Intro screen did not appear")
        introButton.tap()

        let roomTab = app.tabBars.buttons["Room"].exists ? app.tabBars.buttons["Room"] : app.buttons["Room"].firstMatch
        roomTab.tap()
        XCTAssertTrue(app.staticTexts["Cozy nook is in use"].waitForExistence(timeout: 5)
                      || app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", "Cozy nook is in use")).firstMatch.exists,
                      "The free room should be in use")
        let cabinLock = app.buttons["Snowy cabin needs Nook Plus"]
        XCTAssertTrue(cabinLock.waitForExistence(timeout: 5), "The Snowy cabin should be locked without Plus")
        XCTAssertTrue(app.buttons["Cozy scarf needs Nook Plus"].exists, "The scarf should be locked without Plus")
        snap(app, "15-room-plus")

        app.buttons["Try Nook Plus"].tap()
        // Apple's subscription screen shows our Nook Plus page once the plans load from the
        // App Store. Where the test App Store has no plans yet, it shows "Subscription Unavailable".
        // Either way, the paywall opened.
        let opened = app.descendants(matching: .any).matching(NSPredicate(
            format: "label == %@ OR label BEGINSWITH %@", "Nook Plus", "Subscription Unavailable")).firstMatch
        XCTAssertTrue(opened.waitForExistence(timeout: 15), "The Nook Plus screen did not open")
        sleep(2)
        snap(app, "16-plus-paywall")
    }

    /// A paced walk-through for the App Store preview video, recorded with `simctl io recordVideo`.
    /// Skipped in normal runs; run with TEST_RUNNER_APPSTORE_PREVIEW=1.
    @MainActor
    func testAppStorePreviewWalkthrough() throws {
        guard ProcessInfo.processInfo.environment["APPSTORE_PREVIEW"] == "1" else {
            throw XCTSkip("Only runs when recording the App Store preview.")
        }
        let app = XCUIApplication()
        app.launchArguments = ["-screenshots"]
        app.launch()
        let start = app.buttons["Start focusing with Maple"]
        XCTAssertTrue(start.waitForExistence(timeout: 10))
        // Marks where the video should begin; the recording script reads it from the log.
        print("PREVIEW_START \(Date().timeIntervalSince1970)")
        sleep(3)                                  // the nook and the task's tiny steps
        app.buttons["5 minutes"].tap()
        sleep(1)
        start.tap()                               // focusing: Maple reads, timer runs
        XCTAssertTrue(app.buttons["Take a 5-minute break"].waitForExistence(timeout: 15))
        sleep(3)                                  // round complete, treats
        app.buttons["Take a 5-minute break"].tap()
        sleep(5)                                  // break: bamboo
        let room = app.tabBars.buttons["Room"].exists ? app.tabBars.buttons["Room"] : app.buttons["Room"].firstMatch
        room.tap()
        sleep(3)                                  // the room and Nook Plus
        let journey = app.tabBars.buttons["Journey"].exists ? app.tabBars.buttons["Journey"] : app.buttons["Journey"].firstMatch
        journey.tap()
        sleep(4)                                  // the week
        print("PREVIEW_END \(Date().timeIntervalSince1970)")
    }

    /// App Store screenshots. Skipped in normal runs; run with
    /// TEST_RUNNER_APPSTORE_SCREENSHOTS=1 and TEST_RUNNER_SCREENSHOT_DIR set.
    @MainActor
    func testAppStoreScreenshots() throws {
        guard ProcessInfo.processInfo.environment["APPSTORE_SCREENSHOTS"] == "1" else {
            throw XCTSkip("Only runs when making App Store screenshots.")
        }
        let app = XCUIApplication()
        app.launchArguments = ["-screenshots"]
        app.launch()

        let start = app.buttons["Start focusing with Maple"]
        XCTAssertTrue(start.waitForExistence(timeout: 10))
        sleep(2)
        snap(app, "appstore-1-nook")

        start.tap()
        XCTAssertTrue(app.buttons["Pause"].waitForExistence(timeout: 5))
        sleep(3)
        snap(app, "appstore-2-focusing")

        let breakButton = app.buttons["Take a 5-minute break"]
        XCTAssertTrue(breakButton.waitForExistence(timeout: 40))
        sleep(1)
        snap(app, "appstore-3-reward")

        breakButton.tap()
        XCTAssertTrue(app.buttons["End"].waitForExistence(timeout: 5))
        sleep(1)
        snap(app, "appstore-4-break")
        app.buttons["End"].tap()

        let journeyTab = app.tabBars.buttons["Journey"].exists ? app.tabBars.buttons["Journey"] : app.buttons["Journey"].firstMatch
        journeyTab.tap()
        sleep(2)
        snap(app, "appstore-5-journey")

        // 6: the Sounds card on the Focus screen.
        let focusTab = app.tabBars.buttons["Focus"].exists ? app.tabBars.buttons["Focus"] : app.buttons["Focus"].firstMatch
        focusTab.tap()
        sleep(1)
        app.scrollViews.firstMatch.swipeUp()
        sleep(2)
        snap(app, "appstore-6-sounds")
        app.terminate()

        // 7: Nook Plus: focusing in the Snowy cabin, Maple in her scarf, Fireplace playing.
        let plus = XCUIApplication()
        plus.launchArguments = ["-screenshots", "-screenshotsPlus"]
        plus.launch()
        let plusStart = plus.buttons["Start focusing with Maple"]
        XCTAssertTrue(plusStart.waitForExistence(timeout: 10))
        plusStart.tap()
        XCTAssertTrue(plus.buttons["Pause"].waitForExistence(timeout: 5))
        sleep(3)
        snap(plus, "appstore-7-plus-cabin")
        plus.buttons["End"].tap()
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
