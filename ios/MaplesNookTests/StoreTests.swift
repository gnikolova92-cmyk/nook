import StoreKitTest
import XCTest
@testable import MaplesNook

/// Buying, restoring and refunding friends against the test App Store in
/// MaplesNook.storekit. No real money and no purchase dialogs.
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

    func testBuyingPipUnlocksOnlyPipAndLasts() async {
        let store = Store()
        await store.start()
        let outcome = await store.buy(.pip)
        XCTAssertEqual(outcome, .purchased)
        XCTAssertTrue(store.owns(.pip))
        XCTAssertFalse(store.owns(.miso))

        // A fresh launch finds the purchase again from the App Store's records.
        let later = Store()
        await later.start()
        XCTAssertTrue(later.owns(.pip))
        XCTAssertFalse(later.owns(.miso))
    }

    func testRefundLocksPipAgain() async throws {
        let store = Store()
        await store.start()
        let outcome = await store.buy(.pip)
        XCTAssertEqual(outcome, .purchased)

        let transaction = try XCTUnwrap(session.allTransactions().first { $0.productIdentifier == "com.example.maplesnook.pip" })
        try session.refundTransaction(identifier: transaction.identifier)

        let later = Store()
        await later.start()
        XCTAssertFalse(later.owns(.pip), "A refunded friend should be locked again")
    }

    func testRestoreFindsEarlierPurchase() async throws {
        // Bought on "another iPhone": the purchase exists before this store starts.
        try session.buyProduct(productIdentifier: "com.example.maplesnook.miso")
        let store = Store()
        await store.restore()
        XCTAssertTrue(store.owns(.miso))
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
