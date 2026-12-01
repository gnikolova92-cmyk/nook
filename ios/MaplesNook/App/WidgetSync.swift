import Foundation
import WidgetKit

/// Saves the numbers the widgets show and asks them to redraw, but only when something changed.
@MainActor
enum WidgetSync {
    private static var last: WidgetSnapshot?

    static func publish(_ snapshot: WidgetSnapshot) {
        if let last, sameNumbers(last, snapshot) { return }
        last = snapshot
        snapshot.save()
        WidgetCenter.shared.reloadAllTimelines()
    }

    private static func sameNumbers(_ a: WidgetSnapshot, _ b: WidgetSnapshot) -> Bool {
        a.week == b.week && a.todayRounds == b.todayRounds && a.streak == b.streak && a.treats == b.treats
            && Calendar.current.isDate(a.generatedAt, inSameDayAs: b.generatedAt)
    }
}
