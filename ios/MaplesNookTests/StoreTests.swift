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

    func testMapleIsFreeAndFriendsStartLocked() async {
        let store = Store()
        await store.start()
        XCTAssertTrue(store.owns(.maple))
        XCTAssertFalse(store.owns(.pip))
        XCTAssertFalse(store.owns(.miso))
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
}
