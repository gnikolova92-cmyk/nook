import Foundation

enum AppGroup {
    /// Shared storage between the app and its widgets. Change this together with
    /// the bundle identifiers and both .entitlements files when you set your own team.
    static let id = "group.com.example.maplesnook"
}

/// The numbers the widgets show. The app saves it whenever they change.
struct WidgetSnapshot: Codable, Equatable {
    var generatedAt: Date
    /// Minutes per day for the 7 days ending on the day of `generatedAt`, oldest first.
    var week: [Int]
    var todayRounds: Int
    var streak: Int
    var treats: Int

    static let storeKey = "widget.snapshot.v1"

    static let empty = WidgetSnapshot(generatedAt: .now, week: Array(repeating: 0, count: 7),
                                      todayRounds: 0, streak: 0, treats: 0)
    static let sample = WidgetSnapshot(generatedAt: .now, week: [25, 50, 0, 45, 30, 75, 50],
                                       todayRounds: 2, streak: 4, treats: 120)

    var todayMinutes: Int { week.last ?? 0 }

    func minutes(daysAgo: Int) -> Int {
        let i = week.count - 1 - daysAgo
        return week.indices.contains(i) ? week[i] : 0
    }

    static func load() -> WidgetSnapshot? {
        guard let data = UserDefaults(suiteName: AppGroup.id)?.data(forKey: storeKey) else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults(suiteName: AppGroup.id)?.set(data, forKey: Self.storeKey)
    }

    static func clear() {
        UserDefaults(suiteName: AppGroup.id)?.removeObject(forKey: storeKey)
    }

    /// The same data as seen on a later day: the week moves along, today starts at zero,
    /// and the streak ends once a full day has passed without a round.
    /// (The cozy pass is not applied here; the app shows the exact streak when opened.)
    func asOf(_ date: Date, calendar: Calendar = .current) -> WidgetSnapshot {
        let savedDay = calendar.startOfDay(for: generatedAt)
        let day = calendar.startOfDay(for: date)
        let passed = calendar.dateComponents([.day], from: savedDay, to: day).day ?? 0
        guard passed > 0 else { return self }

        var copy = self
        let shift = min(passed, week.count)
        copy.week = Array(week.dropFirst(shift)) + Array(repeating: 0, count: shift)
        copy.todayRounds = 0
        copy.generatedAt = date
        // The last day that counted: the saved day if it had a round, otherwise the day before.
        let lastActiveGap = todayMinutes > 0 ? passed : passed + 1
        if lastActiveGap > 1 { copy.streak = 0 }
        return copy
    }
}
