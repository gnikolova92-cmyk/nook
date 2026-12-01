import ActivityKit
import SwiftUI
import UIKit
import WidgetKit

@main
struct MaplesNookWidgetsBundle: WidgetBundle {
    var body: some Widget {
        FocusLiveActivityWidget()
    }
}

/// The Lock Screen timer and Dynamic Island for a focus round or break.
struct FocusLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FocusActivityAttributes.self) { context in
            LockScreenView(context: context)
                .activityBackgroundTint(Palette.background)
                .activitySystemActionForegroundColor(Palette.accent)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    MapleFace(size: 44)
                        .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    TimerText(state: context.state, isStale: context.isStale)
                        .font(.system(size: 28, weight: .heavy, design: .rounded).monospacedDigit())
                        .foregroundStyle(Palette.tint(context.state.kind))
                        .frame(maxWidth: 96, alignment: .trailing)
                        .padding(.trailing, 4)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(Copy.title(context.state, isStale: context.isStale))
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(Copy.detail(context.state, task: context.attributes.task, isStale: context.isStale))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                        RoundProgress(state: context.state, isStale: context.isStale)
                    }
                    .padding(.horizontal, 4)
                }
            } compactLeading: {
                MapleFace(size: 24)
            } compactTrailing: {
                TimerText(state: context.state, isStale: context.isStale)
                    .font(.system(size: 14, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(Palette.tint(context.state.kind))
                    .frame(maxWidth: 48)
            } minimal: {
                MapleFace(size: 24)
            }
            .keylineTint(Palette.accent)
        }
    }
}

private struct LockScreenView: View {
    let context: ActivityViewContext<FocusActivityAttributes>

    var body: some View {
        let state = context.state
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                MapleFace(size: 52)
                VStack(alignment: .leading, spacing: 2) {
                    Text(Copy.title(state, isStale: context.isStale))
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .foregroundStyle(Palette.ink)
                    Text(Copy.detail(state, task: context.attributes.task, isStale: context.isStale))
                        .font(.subheadline)
                        .foregroundStyle(Palette.muted)
                        .lineLimit(2)
                }
                Spacer(minLength: 8)
                TimerText(state: state, isStale: context.isStale)
                    .font(.system(size: 34, weight: .heavy, design: .rounded).monospacedDigit())
                    .foregroundStyle(Palette.tint(state.kind))
                    .frame(maxWidth: 110, alignment: .trailing)
            }
            RoundProgress(state: state, isStale: context.isStale)
        }
        .padding(16)
    }
}

/// Counts down by itself while running; shows the time left when paused.
private struct TimerText: View {
    let state: FocusActivityAttributes.ContentState
    let isStale: Bool

    var body: some View {
        if isStale {
            Text("Done")
        } else if let left = state.pausedRemaining {
            Text(Copy.clock(left))
        } else {
            Text(timerInterval: state.startDate...state.endDate, countsDown: true)
                .multilineTextAlignment(.trailing)
        }
    }
}

private struct RoundProgress: View {
    let state: FocusActivityAttributes.ContentState
    let isStale: Bool

    var body: some View {
        Group {
            if isStale {
                ProgressView(value: 1)
            } else if let left = state.pausedRemaining {
                ProgressView(value: max(0, min(1, 1 - left / max(state.totalSeconds, 1))))
            } else {
                ProgressView(timerInterval: state.startDate...state.endDate, countsDown: false) {
                    EmptyView()
                } currentValueLabel: {
                    EmptyView()
                }
            }
        }
        .progressViewStyle(.linear)
        .tint(Palette.tint(state.kind))
    }
}

private struct MapleFace: View {
    let size: CGFloat

    var body: some View {
        Image("MapleFace")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .background(Palette.accent.opacity(0.18), in: Circle())
            .clipShape(Circle())
            .accessibilityLabel("Maple")
    }
}

private enum Copy {
    static func title(_ state: FocusActivityAttributes.ContentState, isStale: Bool) -> String {
        if isStale {
            return state.kind == .focus ? "Round complete!" : "Break's over"
        }
        if state.isPaused { return "Paused with Maple" }
        return state.kind == .focus ? "Focusing with Maple" : "Break with Maple"
    }

    static func detail(_ state: FocusActivityAttributes.ContentState, task: String, isStale: Bool) -> String {
        if isStale {
            return state.kind == .focus ? "Open Maple's Nook to collect your treats." : "Maple is ready when you are."
        }
        if state.kind == .rest { return "Stretch and sip some water. Maple is munching bamboo." }
        if let step = state.step { return "Now: \(step)" }
        return task
    }

    static func clock(_ seconds: Double) -> String {
        let s = Int(seconds.rounded(.up))
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}

/// Colors matching the app. Live Activities follow the system light or dark appearance.
private enum Palette {
    static let accent = dynamic(light: 0x6B4BA8, dark: 0xB49DF2)
    static let leaf = dynamic(light: 0x5C9E69, dark: 0x6FB57B)
    static let ink = dynamic(light: 0x29243F, dark: 0xECEAF7)
    static let muted = dynamic(light: 0x6B6688, dark: 0xA39FBD)
    static let background = dynamic(light: 0xF3F2FB, dark: 0x1F1C2C)

    static func tint(_ kind: FocusActivityAttributes.Kind) -> Color { kind == .focus ? accent : leaf }

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255,
                           green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255,
                           alpha: 1)
        })
    }
}
