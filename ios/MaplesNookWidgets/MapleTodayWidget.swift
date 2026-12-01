import SwiftUI
import WidgetKit

struct TodayEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

struct TodayProvider: TimelineProvider {
    func placeholder(in context: Context) -> TodayEntry {
        TodayEntry(date: .now, snapshot: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (TodayEntry) -> Void) {
        // In the widget gallery, show sample numbers until the app has saved real ones.
        if context.isPreview && WidgetSnapshot.load() == nil {
            completion(placeholder(in: context))
        } else {
            completion(entry(at: .now))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TodayEntry>) -> Void) {
        // The app asks for a reload whenever the numbers change. The second entry
        // starts a fresh day at midnight even if the app isn't opened.
        let now = Date.now
        let calendar = Calendar.current
        let midnight = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now.addingTimeInterval(86_400)
        completion(Timeline(entries: [entry(at: now), entry(at: midnight)], policy: .atEnd))
    }

    private func entry(at date: Date) -> TodayEntry {
        TodayEntry(date: date, snapshot: (WidgetSnapshot.load() ?? .empty).asOf(date))
    }
}

struct MapleTodayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "MapleTodayWidget", provider: TodayProvider()) { entry in
            TodayWidgetView(entry: entry)
        }
        .configurationDisplayName("Today with Maple")
        .description("Your focus minutes, streak and week at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

struct TodayWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: TodayEntry

    var body: some View {
        content
            .containerBackground(for: .widget) { WidgetPalette.background }
    }

    @ViewBuilder
    private var content: some View {
        switch family {
        case .systemMedium:
            TodayMediumView(snapshot: entry.snapshot, date: entry.date)
        case .accessoryCircular:
            TodayCircularView(minutes: entry.snapshot.todayMinutes)
        case .accessoryRectangular:
            TodayRectangularView(snapshot: entry.snapshot)
        case .accessoryInline:
            Text("\(entry.snapshot.todayMinutes) min today · \(entry.snapshot.streak) day streak")
        default:
            TodaySmallView(snapshot: entry.snapshot)
        }
    }
}
