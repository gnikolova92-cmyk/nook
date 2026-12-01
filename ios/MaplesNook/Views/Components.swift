import SwiftUI

struct Eyebrow: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 11, weight: .bold))
            .tracking(0.9)
            .foregroundStyle(Theme.muted)
    }
}

struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface2, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

extension View {
    func card() -> some View { modifier(CardBackground()) }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 19, weight: .bold, design: .rounded))
            .foregroundStyle(Theme.accentInk)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .bold))
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.line, lineWidth: 1.5))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Small pill-shaped toggle used for tags and durations.
struct ChipButton<Label: View>: View {
    let selected: Bool
    let action: () -> Void
    @ViewBuilder let label: () -> Label

    var body: some View {
        Button(action: action) {
            label()
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(selected ? Theme.accentSoft : Theme.surface, in: Capsule())
                .overlay(Capsule().stroke(selected ? Theme.accent : Theme.line, lineWidth: 1.5))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct SpeechBubble: View {
    let text: String
    var speaker = "Maple"

    var body: some View {
        Text(text)
            .font(.hand(15))
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Theme.surface, in: UnevenRoundedRectangle(topLeadingRadius: 16, bottomLeadingRadius: 16,
                                                                  bottomTrailingRadius: 4, topTrailingRadius: 16,
                                                                  style: .continuous))
            .shadow(color: .black.opacity(0.15), radius: 6, y: 3)
            .frame(maxWidth: 200, alignment: .trailing)
            .id(text)
            .transition(.opacity.combined(with: .offset(y: -4)))
            .accessibilityLabel("\(speaker) says: \(text)")
    }
}

struct HeaderBar: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(spacing: 10) {
            MapleIcon().frame(width: 36, height: 36)
            VStack(alignment: .leading, spacing: 1) {
                Text("Maple's Nook").font(.display(22)).foregroundStyle(Theme.ink)
                Eyebrow("Focus with \(model.companion.name)")
            }
            Spacer(minLength: 8)
            HStack(spacing: 6) {
                Label {
                    Text("\(model.streak.days)")
                } icon: {
                    Image(systemName: "flame.fill").foregroundStyle(Theme.honey)
                }
                .accessibilityLabel("\(model.streak.days) day streak")
                .modifier(PillStyle())
                Label {
                    Text("\(model.state.treats)").contentTransition(.numericText())
                } icon: {
                    TreatIcon().frame(width: 16, height: 16)
                }
                .accessibilityLabel("\(model.state.treats) treats")
                .modifier(PillStyle())
            }
            .animation(.snappy, value: model.state.treats)
        }
    }
}

private struct PillStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .labelStyle(TightLabelStyle())
            .font(.system(size: 13, weight: .bold).monospacedDigit())
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Theme.surface2, in: Capsule())
    }
}

private struct TightLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 5) {
            configuration.icon
            configuration.title
        }
    }
}
