import StoreKit
import SwiftUI

/// The Nook Plus paywall. Uses Apple's own subscription screen, which shows each plan's price,
/// billing period, free trial and renewal terms, plus Restore and the policy links App Review expects.
struct PlusPaywall: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model
    @Environment(Store.self) private var store

    /// Apple's standard license agreement, used as the Terms of Use.
    static let termsURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
    static let privacyURL = URL(string: "https://claude.ai/artifact/73WzMoWzgai5dAoD6VQbsm")!

    var body: some View {
        SubscriptionStoreView(productIDs: PlusPlan.productIDs) {
            PlusMarketing()
        }
        .subscriptionStoreControlStyle(.picker)
        .subscriptionStoreButtonLabel(.multiline)
        .storeButton(.visible, for: .restorePurchases)
        .storeButton(.visible, for: .cancellation)
        .subscriptionStorePolicyDestination(url: Self.termsURL, for: .termsOfService)
        .subscriptionStorePolicyDestination(url: Self.privacyURL, for: .privacyPolicy)
        .tint(Theme.accent)
        .onInAppPurchaseCompletion { _, result in
            guard case .success(.success(let verification)) = result else { return }
            await store.record(verification)
            model.say("Welcome to Nook Plus! Let's get cozy.")
            dismiss()
        }
        // Apple's Restore button on this screen syncs with the App Store but doesn't tell
        // the app, so check purchases again when the screen closes.
        .onDisappear {
            Task { await store.refreshPurchases() }
        }
    }
}

private struct PlusMarketing: View {
    var body: some View {
        VStack(spacing: 14) {
            RoomThumbnail(theme: .snowyCabin, outfit: .scarf)
                .frame(maxWidth: 300)
                .shadow(color: .black.opacity(0.12), radius: 10, y: 4)
            Text("Nook Plus")
                .font(.display(32))
                .foregroundStyle(Theme.ink)
            Text("Everything in the nook, and everything new.")
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
            VStack(alignment: .leading, spacing: 10) {
                PlusPerk(icon: "house.fill", text: "The Snowy cabin, with a crackling fire")
                PlusPerk(icon: "music.note", text: "Fireplace and Ocean waves focus music")
                PlusPerk(icon: "pawprint.fill", text: "Pip and Miso move in")
                PlusPerk(icon: "gift.fill", text: "A cozy scarf for Maple, Pip and Miso")
                PlusPerk(icon: "sparkles", text: "New rooms, music and outfits as they arrive")
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }
}

private struct PlusPerk: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Theme.accent)
                .frame(width: 30, height: 30)
                .background(Theme.accentSoft, in: Circle())
            Text(text)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.ink)
        }
    }
}
