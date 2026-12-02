import SwiftUI

struct FocusView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            Group {
                if let run = model.run {
                    RunningPanel(run: run)
                } else {
                    SetupPanel()
                }
            }
            .padding(16)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.surface)
    }
}

private struct SetupPanel: View {
    @Environment(AppModel.self) private var model
    private let durations = [5, 15, 25, 45]

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                Eyebrow("What are we working on?")
                TextField("e.g. Finish history essay intro", text: $model.state.task)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.ink)
                    .submitLabel(.done)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Theme.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(FocusTag.allCases) { tag in
                            ChipButton(selected: model.state.tag == tag) {
                                model.state.tag = tag
                            } label: {
                                HStack(spacing: 6) {
                                    Circle().fill(tag.color).frame(width: 8, height: 8)
                                    Text(tag.rawValue).font(.system(size: 13, weight: .bold))
                                }
                                .foregroundStyle(Theme.ink)
                            }
                        }
                    }
                    .padding(2)
                }

                Button {
                    model.breakIntoSteps()
                } label: {
                    Label("Break it into tiny steps", systemImage: "list.bullet.indent")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.accent)
                }
                .buttonStyle(.plain)

                if !model.state.steps.isEmpty {
                    VStack(spacing: 4) {
                        ForEach(model.state.steps) { step in
                            StepRow(step: step, isCurrent: step.id == model.currentStep?.id) {
                                model.toggleStep(step.id)
                            }
                        }
                    }
                }

            }
            .card()

            HStack(spacing: 6) {
                ForEach(durations, id: \.self) { minutes in
                    ChipButton(selected: model.state.minutes == minutes) {
                        model.state.minutes = minutes
                    } label: {
                        VStack(spacing: 0) {
                            Text("\(minutes)").font(.display(17))
                            Text("min").font(.system(size: 10, weight: .semibold)).foregroundStyle(Theme.muted)
                        }
                        .foregroundStyle(Theme.ink)
                        .frame(width: 36)
                    }
                    .accessibilityLabel("\(minutes) minutes")
                }
                Spacer(minLength: 0)
            }

            SoundsCard()

            #if DEBUG
            if !AppModel.isScreenshotMode {
                Toggle("Demo speed (1 minute lasts 1 second)", isOn: $model.state.demoSpeed)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                    .tint(Theme.accent)
            }
            #endif

            Button("Start focusing with \(model.companion.name)") { model.startFocus() }
                .buttonStyle(PrimaryButtonStyle())
        }
    }
}

/// Focus music and chime settings, under the session lengths.
private struct SoundsCard: View {
    @Environment(AppModel.self) private var model
    @Environment(Store.self) private var store

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 10) {
            Eyebrow("Sounds")
            HStack {
                Label("Focus music", systemImage: "music.note")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                Spacer()
                Picker("Focus music", selection: Binding(
                    get: { model.state.focusMusic },
                    set: { track in
                        // Plus tracks open the Nook Plus screen instead of playing.
                        if let track, !store.canUse(track) {
                            model.showPlus = true
                        } else {
                            model.state.focusMusic = track
                        }
                    }
                )) {
                    Text("Off").tag(FocusMusic?.none)
                    ForEach(FocusMusic.allCases) { track in
                        Text(store.canUse(track) ? track.name : "\(track.name) · Plus").tag(Optional(track))
                    }
                }
                .pickerStyle(.menu)
                .tint(Theme.accent)
            }
            Toggle(isOn: Binding(
                get: { model.chimeOn },
                set: { model.state.chimeOff = $0 ? nil : true }
            )) {
                Label("Happy chime when time's up", systemImage: "bell.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.ink)
            }
            .tint(Theme.accent)
            Text("Music plays only during focus rounds and mixes with your own music.")
                .font(.caption)
                .foregroundStyle(Theme.muted)
        }
        .card()
        .onChange(of: model.state.focusMusic) { _, track in
            // Let people hear a track while choosing.
            guard model.run == nil else { return }
            if let track { Sound.shared.preview(track) } else { Sound.shared.stopMusic() }
        }
        .onChange(of: model.state.chimeOff) { _, off in
            if off == nil { Sound.shared.playChime("round-done") }
        }
    }
}

private struct StepRow: View {
    let step: TaskStep
    let isCurrent: Bool
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: step.done ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(step.done ? Theme.leaf : Theme.muted)
                Text(step.text)
                    .font(.system(size: 14, weight: isCurrent ? .bold : .regular))
                    .strikethrough(step.done)
                    .foregroundStyle(step.done ? Theme.muted : Theme.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(8)
            .background(isCurrent ? Theme.surface : Color.clear, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(step.done ? .isSelected : [])
    }
}

private struct RunningPanel: View {
    @Environment(AppModel.self) private var model
    let run: ActiveRun

    var body: some View {
        let remaining = run.remaining(at: model.now)
        let progress = run.totalSeconds > 0 ? 1 - remaining / run.totalSeconds : 1
        // In demo speed, show the time as if it were a real round.
        let shown = run.demo ? remaining * 60 : remaining
        let tint = run.kind == .focus ? Theme.accent : Theme.leaf

        VStack(spacing: 14) {
            ZStack {
                Circle().stroke(Theme.surface2, lineWidth: 12)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(tint, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 4) {
                    Text(Self.format(shown))
                        .font(.display(40).monospacedDigit())
                        .foregroundStyle(Theme.ink)
                    Eyebrow(run.isPaused ? "Paused" : (run.kind == .focus ? "Focusing" : "Break"))
                }
            }
            .frame(width: 168, height: 168)
            .accessibilityElement(children: .combine)

            if run.kind == .focus {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Eyebrow("Right now, just this")
                        Text(model.currentStep?.text ?? "Keep going on \(model.state.task.lowercased()).")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Theme.ink)
                    }
                    Spacer(minLength: 0)
                    if model.currentStep != nil {
                        Button("Done") { model.completeCurrentStep() }
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Theme.surface)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Theme.leaf, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .buttonStyle(.plain)
                    }
                }
                .card()
            }

            HStack(spacing: 8) {
                Button(run.isPaused ? "Resume" : "Pause") { model.togglePause() }
                if run.kind == .focus {
                    Button("I drifted off") { model.drifted() }
                }
                Button("End") { model.endEarly() }
            }
            .buttonStyle(SecondaryButtonStyle())

            if run.kind == .focus, let track = model.state.focusMusic {
                Button {
                    model.toggleRoundMusic()
                } label: {
                    Label(model.musicMuted ? "\(track.name) is muted" : "Playing \(track.name)",
                          systemImage: model.musicMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(model.musicMuted ? "Unmute focus music" : "Mute focus music")
            }

            if run.kind == .focus {
                Text("Drifting off is normal. Tap the button and \(model.companion.name) helps you back in, with no penalty.")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    static func format(_ seconds: Double) -> String {
        let s = Int(seconds.rounded(.up))
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}
