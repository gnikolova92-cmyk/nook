import StoreKitTest
import XCTest
@testable import MaplesNook

/// The store against the test App Store in MaplesNook.storekit, no real money.
/// Buying shows a confirmation sheet that unit tests can't tap, so buying is
/// covered by the UI test testBuyingPipUnlocksIt.
@MainActor
final class StoreTests: XCTestCase {
    private var session: SKTestSession!

    override func setUp() async throws {
        let url = try XCTUnwrap(Bundle(for: StoreTests.self).url(forResource: "MaplesNook", withExtension: "storekit"),
                                "MaplesNook.storekit is missing from the test bundle")
        session = try SKTestSession(contentsOf: url)
        session.resetToDefaultState()
        session.disableDialogs = true
        session.clearTransactions()
    }

    override func tearDown() async throws {
        session.clearTransactions()
    }

    func testPricesLoadForPipAndMiso() async {
        let store = Store()
        await store.start()
        XCTAssertTrue(store.isReady)
        XCTAssertFalse(store.products.isEmpty, "Prices did not load")
        XCTAssertEqual(store.product(for: .pip)?.displayPrice, "$1.99")
        XCTAssertEqual(store.product(for: .miso)?.displayPrice, "$1.99")
        XCTAssertNil(store.product(for: .maple), "Maple is free and has no product")
    }

    func testMapleIsFree() async {
        let store = Store()
        await store.start()
        XCTAssertTrue(store.owns(.maple))
    }

    func testFriendsStartLocked() async throws {
        let store = Store()
        await store.start()
        // Purchases made by the UI test or by hand live in Xcode's test App Store,
        // which tests can't clear, so leftovers skip this test instead of failing it.
        let leftovers = [Companion.pip, .miso].filter { store.owns($0) }
        if !leftovers.isEmpty {
            let names = leftovers.map(\.name).joined(separator: " and ")
            throw XCTSkip("""
                \(names) \(leftovers.count == 1 ? "is" : "are") already owned from an earlier run. Delete the purchase in Xcode: \
                Debug → StoreKit → Manage Transactions, then run again.
                """)
        }
        XCTAssertFalse(store.owns(.pip))
        XCTAssertFalse(store.owns(.miso))
    }

    func testNookPlusUnlocksEverythingPlus() {
        let store = Store()
        store.simulatePurchases([PlusPlan.yearly.rawValue])
        XCTAssertTrue(store.hasPlus)
        XCTAssertTrue(store.owns(.pip))
        XCTAssertTrue(store.owns(.miso))
        XCTAssertTrue(store.canUse(RoomTheme.snowyCabin))
        XCTAssertTrue(store.canUse(FocusMusic.fireplace))
        XCTAssertTrue(store.canUse(Outfit.scarf))
    }

    func testWithoutPlusOnlyFreeThingsAreOpen() {
        let store = Store()
        store.simulatePurchases([])
        XCTAssertFalse(store.hasPlus)
        XCTAssertFalse(store.owns(.pip))
        XCTAssertTrue(store.canUse(RoomTheme.nook))
        XCTAssertFalse(store.canUse(RoomTheme.snowyCabin))
        XCTAssertTrue(store.canUse(FocusMusic.cozyKeys))
        XCTAssertFalse(store.canUse(FocusMusic.oceanWaves))
        XCTAssertFalse(store.canUse(Outfit.scarf))
    }

    func testBuyingOnlyPipDoesNotUnlockPlus() {
        let store = Store()
        store.simulatePurchases(["com.gabby.maplesnook.pip"])
        XCTAssertTrue(store.owns(.pip))
        XCTAssertFalse(store.owns(.miso))
        XCTAssertFalse(store.hasPlus)
    }

    func testEndingPlusGoesBackToFreeThings() {
        let model = AppModel()
        model.state.chosenRoom = .snowyCabin
        model.state.focusMusic = .fireplace
        model.state.chosenOutfit = .scarf
        model.dropPlusContent()
        XCTAssertEqual(model.room, .nook)
        XCTAssertNil(model.state.focusMusic)
        XCTAssertNil(model.outfit)

        model.state.focusMusic = .cozyKeys
        model.dropPlusContent()
        XCTAssertEqual(model.state.focusMusic, .cozyKeys, "Free music should stay")
    }

    func testChoosingAFriendMovesThemIn() {
        let model = AppModel()
        model.choose(.pip)
        XCTAssertEqual(model.companion, .pip)
        XCTAssertEqual(model.speech, Companion.pip.lines.greet)
        model.choose(.maple)
        XCTAssertEqual(model.companion, .maple)
        XCTAssertNil(model.state.chosenCompanion)
    }

    func testEveryFriendCanWearTheScarf() {
        let model = AppModel()
        model.choose(.miso)
        model.wear(.scarf)
        XCTAssertEqual(model.companion, .miso, "Miso keeps the cushion and wears the scarf")
        XCTAssertEqual(model.outfit, .scarf)
        model.choose(.pip)
        XCTAssertEqual(model.outfit, .scarf, "The scarf stays on when another friend moves in")
        model.wear(nil)
        XCTAssertNil(model.outfit)
        XCTAssertEqual(model.companion, .pip)
    }
}
