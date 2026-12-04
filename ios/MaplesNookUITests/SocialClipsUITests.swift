import XCTest

/// Paced walk-throughs for short social videos (TikTok, Reels, Shorts), recorded with
/// `simctl io recordVideo` by tools/record_social.sh. Each prints `SOCIAL_SEG <label> <start> <end>`
/// wall-clock marks that tools/make_social.swift cuts the recording by.
/// Skipped in normal runs; run with TEST_RUNNER_SOCIAL_CLIP=<clip name>.
final class SocialClipsUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    private var clip: String? { ProcessInfo.processInfo.environment["SOCIAL_CLIP"] }

    private func now() -> Double { Date().timeIntervalSince1970 }

    private func mark(_ label: String, _ start: Double) {
        print("SOCIAL_SEG \(label) \(start) \(now())")
    }

    private func launch(_ args: [String], companion: String = "Maple") -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-screenshots"] + args
        app.launch()
        XCTAssertTrue(app.buttons["Start focusing with \(companion)"].waitForExistence(timeout: 15))
        sleep(1)
        return app
    }

    /// "Study with me": the nook, start, Maple reads while the timer runs, treats, bamboo break.
    @MainActor
    func testStudyWithMe() throws {
        guard clip == "study" else { throw XCTSkip("Only runs when recording social clips.") }
        let app = launch([])
        var t = now()
        sleep(3)
        mark("nook", t)
        t = now()
        app.buttons["Start focusing with Maple"].tap()
        let breakButton = app.buttons["Take a 5-minute break"]
        XCTAssertTrue(breakButton.waitForExistence(timeout: 60))
        mark("focus", t)
        t = now()
        sleep(3)
        mark("reward", t)
        t = now()
        breakButton.tap()
        sleep(5)
        mark("break", t)
    }

    /// "I drifted off": no guilt, one tiny step back in.
    @MainActor
    func testDriftedOff() throws {
        guard clip == "drift" else { throw XCTSkip("Only runs when recording social clips.") }
        let app = launch([])
        var t = now()
        app.buttons["Start focusing with Maple"].tap()
        sleep(3)
        mark("focus", t)
        t = now()
        app.buttons["I drifted off"].tap()
        sleep(5)
        mark("drift", t)
        t = now()
        app.buttons["Done"].firstMatch.tap()
        sleep(4)
        mark("step", t)
    }

    /// "Pick your study buddy": Maple, Pip and Miso on the cushion.
    @MainActor
    func testPickAFriend() throws {
        guard clip == "friends" else { throw XCTSkip("Only runs when recording social clips.") }
        for (arg, name) in [("maple", "Maple"), ("pip", "Pip"), ("miso", "Miso")] {
            let app = launch(["-companion", arg], companion: name)
            let t = now()
            sleep(4)
            mark(arg, t)
            app.terminate()
        }
    }

    /// "Cozy winter study": the Snowy cabin, the fireplace and the scarf.
    @MainActor
    func testWinterCabin() throws {
        guard clip == "cabin" else { throw XCTSkip("Only runs when recording social clips.") }
        let app = launch(["-screenshotsPlus"])
        var t = now()
        sleep(3)
        mark("cabin", t)
        t = now()
        app.buttons["Start focusing with Maple"].tap()
        sleep(9)
        mark("focus", t)
    }
}
