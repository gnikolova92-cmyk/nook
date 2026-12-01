import SwiftUI
import UIKit
import WidgetKit

/// Colors matching the app, for widgets and the Lock Screen timer.
enum WidgetPalette {
    static let accent = dynamic(light: 0x6B4BA8, dark: 0xB49DF2)
    static let leaf = dynamic(light: 0x5C9E69, dark: 0x6FB57B)
    static let honey = dynamic(light: 0xF2B544, dark: 0xF5C35F)
    static let ink = dynamic(light: 0x29243F, dark: 0xECEAF7)
    static let muted = dynamic(light: 0x6B6688, dark: 0xA39FBD)
    static let background = dynamic(light: 0xF3F2FB, dark: 0x1F1C2C)
    static let pill = dynamic(light: 0xFFFFFF, dark: 0x2F2850)
    static let bar = dynamic(light: 0xBBA6E6, dark: 0x5D4D8E)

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

struct MapleFace: View {
    let size: CGFloat

    var body: some View {
        Image("MapleFace")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .background(WidgetPalette.accent.opacity(0.18), in: Circle())
            .clipShape(Circle())
            .accessibilityLabel("Maple")
    }
}

struct StreakPill: View {
    let days: Int

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "flame.fill").foregroundStyle(WidgetPalette.honey)
            Text("\(days)").foregroundStyle(WidgetPalette.ink)
        }
        .font(.system(size: 13, weight: .bold, design: .rounded).monospacedDigit())
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .background(WidgetPalette.pill, in: Capsule())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(days) day streak")
    }
}

/// Small widget: Maple, today's minutes and the streak.
struct TodaySmallView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                MapleFace(size: 40)
                Spacer(minLength: 4)
                StreakPill(days: snapshot.streak)
            }
            Spacer(minLength: 4)
            Text("\(snapshot.todayMinutes)")
                .font(.system(size: 40, weight: .heavy, design: .rounded).monospacedDigit())
                .foregroundStyle(WidgetPalette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text("min today")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(WidgetPalette.muted)
            Text(footer)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(WidgetPalette.accent)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.top, 3)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var footer: String {
        switch snapshot.todayRounds {
        case 0: return "Tap to focus with Maple"
        case 1: return "1 round with Maple"
        default: return "\(snapshot.todayRounds) rounds with Maple"
        }
    }
}

/// Seven bars for the last seven days, today in purple.
struct WeekBars: View {
    let snapshot: WidgetSnapshot
    let date: Date

    var body: some View {
        let top = max(snapshot.week.max() ?? 0, 30)
        HStack(alignment: .bottom, spacing: 6) {
            ForEach(0..<7, id: \.self) { i in
                let daysAgo = 6 - i
                let minutes = snapshot.minutes(daysAgo: daysAgo)
                VStack(spacing: 4) {
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        Capsule()
                            .fill(daysAgo == 0 ? WidgetPalette.accent : WidgetPalette.bar)
                            .frame(height: max(4, CGFloat(minutes) / CGFloat(top) * 70))
                    }
                    .frame(height: 70)
                    Text(Self.label(daysAgo: daysAgo, from: date))
                        .font(.system(size: 10, weight: daysAgo == 0 ? .heavy : .medium))
                        .foregroundStyle(daysAgo == 0 ? WidgetPalette.ink : WidgetPalette.muted)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("This week: \(snapshot.week.reduce(0, +)) minutes")
    }

    private static func label(daysAgo: Int, from date: Date) -> String {
        let day = Calendar.current.date(byAdding: .day, value: -daysAgo, to: date) ?? date
        let formatter = DateFormatter()
        formatter.setLocalizedDateFormatFromTemplate("EEEEE")
        return formatter.string(from: day)
    }
}

/// Medium widget: today on the left, the week on the right.
struct TodayMediumView: View {
    let snapshot: WidgetSnapshot
    let date: Date

    var body: some View {
        HStack(spacing: 16) {
            TodaySmallView(snapshot: snapshot)
                .frame(width: 128)
            VStack(alignment: .leading, spacing: 8) {
                Text("THIS WEEK")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.8)
                    .foregroundStyle(WidgetPalette.muted)
                Spacer(minLength: 0)
                WeekBars(snapshot: snapshot, date: date)
            }
        }
    }
}

/// Lock Screen: round, minutes today.
struct TodayCircularView: View {
    let minutes: Int

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: -2) {
                Text("\(minutes)")
                    .font(.system(size: 20, weight: .bold, design: .rounded).monospacedDigit())
                    .minimumScaleFactor(0.6)
                Text("min")
                    .font(.system(size: 10, weight: .semibold))
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Lock Screen: rectangle with minutes and streak.
struct TodayRectangularView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text("Maple's Nook")
                .font(.headline)
                .widgetAccentable()
            Text("\(snapshot.todayMinutes) min today")
            Text("\(snapshot.streak) day streak")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
