import SwiftUI

struct RoomView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Eyebrow("Companions")
                CompanionRow(name: "Maple the red panda",
                             blurb: "Your main companion. Tail wrap while you focus, bamboo on breaks.",
                             status: "With you", unlocked: true)
                CompanionRow(name: "Pip the hedgehog",
                             blurb: "Shy and gentle. Moves in with a future update.",
                             status: "200 treats", unlocked: false)
                CompanionRow(name: "Miso the cat",
                             blurb: "A classic cuddly cat. Moves in with a future update.",
                             status: "300 treats", unlocked: false)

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
    }
}

private struct CompanionRow: View {
    let name: String
    let blurb: String
    let status: String
    let unlocked: Bool

    var body: some View {
        HStack(spacing: 12) {
            Group {
                if unlocked {
                    MapleView(mode: .idle)
                } else {
                    Image(systemName: "lock.fill").foregroundStyle(Theme.muted)
                }
            }
            .frame(width: 44, height: 44)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(name).font(.system(size: 14, weight: .bold)).foregroundStyle(Theme.ink)
                Text(blurb).font(.caption).foregroundStyle(Theme.muted)
            }
            Spacer(minLength: 0)
            Text(status)
                .font(.system(size: 12, weight: .heavy))
                .foregroundStyle(unlocked ? Theme.accent : Theme.muted)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(unlocked ? Theme.accentSoft : Theme.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .padding(10)
        .background(Theme.surface2, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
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
