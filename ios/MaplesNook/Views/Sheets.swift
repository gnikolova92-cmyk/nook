import SwiftUI

struct IntroView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            MapleView(mode: .idle)
                .frame(width: 210, height: 200)
            Text("Hi, I'm Maple!")
                .font(.display(32))
                .foregroundStyle(Theme.ink)
            Text("I'm a red panda, and I'm very good at sitting still. Pick one small thing, and I'll sit with you while you do it.")
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.muted)
            Text("Every round you finish earns treats for our nook.")
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.muted)
            Spacer()
            Button("Let's focus together") { model.finishIntro() }
                .buttonStyle(PrimaryButtonStyle())
        }
        .padding(24)
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.surface)
    }
}

struct CompleteSheet: View {
    @Environment(AppModel.self) private var model
    let reward: Reward

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Eyebrow("Round complete · \(reward.tag.rawValue)")
            Text("You and \(reward.companion.name) focused for \(reward.minutes) minutes!")
                .font(.display(28))
                .foregroundStyle(Theme.ink)
            HStack(spacing: 10) {
                TreatIcon().frame(width: 28, height: 28)
                Text("+\(reward.treats) treats").font(.display(22)).foregroundStyle(Theme.ink)
            }
            Text(foundText)
                .font(.subheadline)
                .foregroundStyle(Theme.ink)
                .card()
            Button("Take a 5-minute break") { model.startBreak() }
                .buttonStyle(PrimaryButtonStyle())
            HStack(spacing: 8) {
                Button("Another round") { model.startFocus() }
                Button("Spend treats") {
                    model.reward = nil
                    model.tab = .room
                }
            }
            .buttonStyle(SecondaryButtonStyle())
        }
        .padding(22)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.surface)
    }

    private var foundText: String {
        var text = "\(reward.found) (+\(reward.bonus) bonus)"
        if reward.drifts > 0 {
            text += " You came back \(reward.drifts) \(reward.drifts == 1 ? "time" : "times") after drifting. That counts."
        }
        return text
    }
}
