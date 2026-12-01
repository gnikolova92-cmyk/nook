import ActivityKit
import Foundation

/// The data behind the Lock Screen timer (Live Activity).
/// Shared by the app, which starts and updates it, and the widget extension, which draws it.
struct FocusActivityAttributes: ActivityAttributes {
    enum Kind: String, Codable, Hashable {
        case focus, rest
    }

    struct ContentState: Codable, Hashable {
        var kind: Kind
        /// When the round or break ends, if it isn't paused.
        var endDate: Date
        var totalSeconds: Double
        /// Seconds left when paused; nil while running.
        var pausedRemaining: Double?
        /// The tiny step to do right now, if there is one.
        var step: String?

        var startDate: Date { endDate.addingTimeInterval(-totalSeconds) }
        var isPaused: Bool { pausedRemaining != nil }
    }

    var task: String
}
