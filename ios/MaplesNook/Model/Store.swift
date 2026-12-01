import Foundation
import Observation
import StoreKit

/// In-app purchases for the friends. Maple is free; Pip and Miso are one-time purchases.
/// The App Store's record of purchases is the source of truth, so nothing is saved here.
@MainActor
@Observable
final class Store {
    enum Outcome: Equatable {
        case purchased, pending, cancelled, failed
    }

    private(set) var products: [String: Product] = [:]
    private(set) var purchasedIDs: Set<String> = []
    /// True once prices and earlier purchases have been checked at least once.
    private(set) var isReady = false
    private(set) var isBusy = false

    @ObservationIgnored private var updates: Task<Void, Never>?

    init() {
        // Purchases can also arrive outside a tap in the app: Ask to Buy approvals,
        // purchases on another device, refunds.
        updates = Task { [weak self] in
            for await result in Transaction.updates {
                await self?.handle(result)
            }
        }
    }

    func start() async {
        await loadProducts()
        await refreshPurchases()
        isReady = true
    }

    /// Loads prices, trying a few times: the App Store can come back empty right
    /// after launch or on a flaky connection.
    func loadProducts(attempts: Int = 4) async {
        let ids = Companion.allCases.compactMap(\.productID)
        for attempt in 1...max(attempts, 1) {
            if let list = try? await Product.products(for: ids), !list.isEmpty {
                products = Dictionary(uniqueKeysWithValues: list.map { ($0.id, $0) })
                return
            }
            if attempt < attempts {
                try? await Task.sleep(for: .seconds(Double(attempt)))
            }
        }
    }

    func refreshPurchases() async {
        var ids = Set<String>()
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result, transaction.revocationDate == nil {
                ids.insert(transaction.productID)
            }
        }
        purchasedIDs = ids
    }

    func owns(_ companion: Companion) -> Bool {
        guard let id = companion.productID else { return true }
        return purchasedIDs.contains(id)
    }

    func product(for companion: Companion) -> Product? {
        companion.productID.flatMap { products[$0] }
    }

    func buy(_ companion: Companion) async -> Outcome {
        guard let product = product(for: companion) else { return .failed }
        isBusy = true
        defer { isBusy = false }
        do {
            switch try await product.purchase() {
            case .success(let verification):
                guard case .verified(let transaction) = verification else { return .failed }
                purchasedIDs.insert(transaction.productID)
                await transaction.finish()
                return .purchased
            case .pending:
                return .pending
            case .userCancelled:
                return .cancelled
            @unknown default:
                return .failed
            }
        } catch {
            return .failed
        }
    }

    /// Asks the App Store for this Apple ID's purchases again, for a new phone or a reinstall.
    func restore() async {
        isBusy = true
        defer { isBusy = false }
        try? await AppStore.sync()
        await refreshPurchases()
    }

    private func handle(_ result: VerificationResult<Transaction>) async {
        guard case .verified(let transaction) = result else { return }
        if transaction.revocationDate == nil {
            purchasedIDs.insert(transaction.productID)
        } else {
            purchasedIDs.remove(transaction.productID)
        }
        await transaction.finish()
    }
}
