import SwiftUI

struct RoomView: View {
    @Environment(AppModel.self) private var model
    @Environment(Store.self) private var store

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                PlusBanner()

                Eyebrow("Rooms")
                ForEach(RoomTheme.allCases) { theme in
                    RoomThemeRow(theme: theme)
                }

                Eyebrow("Outfits")
                    .padding(.top, 6)
                ForEach(Outfit.allCases) { outfit in
                    OutfitRow(outfit: outfit)
                }

                Eyebrow("Companions")
                    .padding(.top, 6)
                ForEach(Companion.allCases) { companion in
                    CompanionRow(companion: companion)
                }
                RestoreRow()

                HStack {
                    Eyebrow("Decorate the nook")
                    Spacer()
                    Text("Earn treats by finishing rounds")
                        .font(.caption)
                        .foregroundStyle(Theme.muted)
                }
                .padding(.top, 6)

                ForEach(Decoration.shopOrder) { item in
                    DecorationRow(item: item)
                }
            }
            .padding(16)
        }
        .background(Theme.surface)
        .task {
            // Try again for prices that didn't load at launch, e.g. offline then.
            if store.isReady && store.products.isEmpty { await store.loadProducts() }
        }
    }
}

private struct CompanionRow: View {
    @Environment(AppModel.self) private var model
    @Environment(Store.self) private var store
    let companion: Companion

    var body: some View {
        let owned = store.owns(companion)
        let chosen = model.companion == companion

        HStack(spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                CompanionPortrait(companion: companion)
                    .opacity(owned ? 1 : 0.55)
                if !owned {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Theme.muted)
                        .padding(3)
                        .background(Theme.surface, in: Circle())
                }
            }
            .frame(width: 44, height: 44)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text("\(companion.name) the \(companion.kind)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.ink)
                Text(owned ? companion.blurb : companion.blurb + " Or included with Nook Plus.")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
            }
            Spacer(minLength: 0)
            action(owned: owned, chosen: chosen)
                .font(.system(size: 13, weight: .bold).monospacedDigit())
        }
        .padding(10)
        .background(Theme.surface2, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    @ViewBuilder
    private func action(owned: Bool, chosen: Bool) -> some View {
        if chosen {
            Text("With you")
                .foregroundStyle(Theme.accent)
                .frame(minWidth: 70)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(Theme.accentSoft, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .accessibilityLabel("\(companion.name) is with you")
        } else if owned {
            Button("Choose") { model.choose(companion) }
                .foregroundStyle(Theme.ink)
                .background(Theme.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.line, lineWidth: 1.5))
                .buttonStyle(RowButtonStyle())
                .accessibilityLabel("Choose \(companion.name)")
        } else if let product = store.product(for: companion) {
            Button("Buy · \(product.displayPrice)") { buy() }
                .foregroundStyle(Theme.accent)
                .background(Theme.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.accent, lineWidth: 1.5))
                .buttonStyle(RowButtonStyle())
                .disabled(store.isBusy)
                .accessibilityLabel("Buy \(companion.name) for \(product.displayPrice)")
        } else {
            Text(store.isReady ? "Coming soon" : "Loading…")
                .foregroundStyle(Theme.muted)
                .frame(minWidth: 70)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
        }
    }

    private func buy() {
        Task {
            switch await store.buy(companion) {
            case .purchased:
                model.choose(companion)
            case .pending:
                model.say("Waiting for approval. \(companion.name) will move in as soon as it's approved.")
            case .cancelled:
                break
            case .failed:
                model.say("That purchase didn't go through. Please try again in a moment.")
            }
        }
    }
}

/// Invites people to try Nook Plus, or shows that they have it.
private struct PlusBanner: View {
    @Environment(AppModel.self) private var model
    @Environment(Store.self) private var store
    @State private var managing = false

    var body: some View {
        if store.hasPlus {
            HStack {
                Label("You have Nook Plus", systemImage: "sparkles")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.accent)
                Spacer()
                Button("Manage") { managing = true }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Theme.accent)
            }
            .card()
            .manageSubscriptionsSheet(isPresented: $managing)
        } else {
            Button {
                model.showPlus = true
            } label: {
                HStack(spacing: 14) {
                    RoomThumbnail(theme: .snowyCabin, outfit: .scarf)
                        .frame(width: 104)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Try Nook Plus")
                            .font(.display(20))
                            .foregroundStyle(Theme.ink)
                        Text("A snowy cabin, new music, Pip and Miso, and a cozy scarf. Free trial for new subscribers.")
                            .font(.caption)
                            .foregroundStyle(Theme.muted)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.accent)
                }
                .padding(12)
                .background(Theme.accentSoft, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Try Nook Plus")
            .accessibilityHint("A snowy cabin, new music, Pip and Miso, and a cozy scarf.")
        }
    }
}

/// A row for a room theme: Use, In use, or Plus.
private struct RoomThemeRow: View {
    @Environment(AppModel.self) private var model
    @Environment(Store.self) private var store
    let theme: RoomTheme

    var body: some View {
        HStack(spacing: 12) {
            RoomThumbnail(theme: theme)
                .frame(width: 72)
            VStack(alignment: .leading, spacing: 2) {
                Text(theme.name).font(.system(size: 14, weight: .bold)).foregroundStyle(Theme.ink)
                Text(theme.blurb).font(.caption).foregroundStyle(Theme.muted)
            }
            Spacer(minLength: 0)
            Group {
                if model.room == theme {
                    Text("In use")
                        .foregroundStyle(Theme.accent)
                        .frame(minWidth: 70)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(Theme.accentSoft, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .accessibilityLabel("\(theme.name) is in use")
                } else if store.canUse(theme) {
                    Button("Use") { model.chooseRoom(theme) }
                        .foregroundStyle(Theme.ink)
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.line, lineWidth: 1.5))
                        .buttonStyle(RowButtonStyle())
                        .accessibilityLabel("Use \(theme.name)")
                } else {
                    PlusLockButton(label: "\(theme.name) needs Nook Plus")
                }
            }
            .font(.system(size: 13, weight: .bold))
        }
        .padding(10)
        .background(Theme.surface2, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

/// A row for an outfit, shown on whoever is on the cushion: Wear, Take off, or Plus.
private struct OutfitRow: View {
    @Environment(AppModel.self) private var model
    @Environment(Store.self) private var store
    let outfit: Outfit

    var body: some View {
        HStack(spacing: 12) {
            CompanionPortrait(companion: model.companion, outfit: outfit)
                .frame(width: 44, height: 44)
                .background(Theme.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(outfit.name).font(.system(size: 14, weight: .bold)).foregroundStyle(Theme.ink)
                Text(outfit.blurb).font(.caption).foregroundStyle(Theme.muted)
            }
            Spacer(minLength: 0)
            Group {
                if model.outfit == outfit {
                    Button("Take off") { model.wear(nil) }
                        .foregroundStyle(Theme.accent)
                        .background(Theme.accentSoft, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .buttonStyle(RowButtonStyle())
                        .accessibilityLabel("Take off \(outfit.name)")
                } else if store.canUse(outfit) {
                    Button("Wear") { model.wear(outfit) }
                        .foregroundStyle(Theme.ink)
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.line, lineWidth: 1.5))
                        .buttonStyle(RowButtonStyle())
                        .accessibilityLabel("Wear \(outfit.name)")
                } else {
                    PlusLockButton(label: "\(outfit.name) needs Nook Plus")
                }
            }
            .font(.system(size: 13, weight: .bold))
        }
        .padding(10)
        .background(Theme.surface2, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

/// "Plus" with a lock; opens the Nook Plus screen.
private struct PlusLockButton: View {
    @Environment(AppModel.self) private var model
    let label: String

    var body: some View {
        Button {
            model.showPlus = true
        } label: {
            Label("Plus", systemImage: "lock.fill")
                .labelStyle(.titleAndIcon)
        }
        .foregroundStyle(Theme.accent)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.accent, lineWidth: 1.5))
        .buttonStyle(RowButtonStyle())
        .accessibilityLabel(label)
    }
}

private struct RestoreRow: View {
    @Environment(AppModel.self) private var model
    @Environment(Store.self) private var store

    var body: some View {
        HStack {
            Text("Bought friends on another iPhone?")
                .font(.caption)
                .foregroundStyle(Theme.muted)
            Spacer()
            Button("Restore purchases") {
                Task {
                    switch await store.restore() {
                    case .restored:
                        model.say(store.hasPlus
                                  ? "All set. Nook Plus and your friends are back."
                                  : "All set. Any friends you bought are back in the nook.")
                    case .nothingFound:
                        model.say("I looked, but this Apple ID has no purchases to restore.")
                    case .failed:
                        model.say("I couldn't reach the App Store. Check your connection and try again.")
                    }
                }
            }
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(Theme.accent)
            .disabled(store.isBusy)
        }
        .padding(.horizontal, 4)
    }
}

private struct DecorationRow: View {
    @Environment(AppModel.self) private var model
    let item: Decoration

    var body: some View {
        let owned = model.state.owned.contains(item)
        let shown = model.isShown(item)

        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(item.swatch)
                .frame(width: 34, height: 34)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name).font(.system(size: 14, weight: .bold)).foregroundStyle(Theme.ink)
                Text(item.blurb).font(.caption).foregroundStyle(Theme.muted)
            }
            Spacer(minLength: 0)
            Group {
                if owned {
                    Button(shown ? "In room" : "Stored") { model.toggleShown(item) }
                        .foregroundStyle(Theme.ink)
                        .background(shown ? Theme.accentSoft : Theme.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(shown ? Theme.accent : Theme.line, lineWidth: 1.5))
                } else {
                    Button("Buy · \(item.cost)") { model.buy(item) }
                        .foregroundStyle(Theme.accent)
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.accent, lineWidth: 1.5))
                        .disabled(model.state.treats < item.cost)
                        .opacity(model.state.treats < item.cost ? 0.45 : 1)
                }
            }
            .font(.system(size: 13, weight: .bold).monospacedDigit())
            .buttonStyle(RowButtonStyle())
        }
        .padding(10)
        .background(Theme.surface2, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

private struct RowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(minWidth: 70)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}
