import ActivityKit
import Foundation

/// Starts, updates and ends the Lock Screen timer for the current round or break.
@MainActor
enum FocusLiveActivity {
    private static var current: Activity<FocusActivityAttributes>?

    static func start(task: String, state: FocusActivityAttributes.ContentState) {
        endAll()
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let content = ActivityContent(state: state, staleDate: state.isPaused ? nil : state.endDate)
        current = try? Activity.request(attributes: FocusActivityAttributes(task: task),
                                        content: content, pushType: nil)
    }

    static func update(_ state: FocusActivityAttributes.ContentState) {
        guard let activity = current else { return }
        let content = ActivityContent(state: state, staleDate: state.isPaused ? nil : state.endDate)
        Task { await activity.update(content) }
    }

    /// Ends every timer, including any left over from an earlier launch.
    static func endAll() {
        current = nil
        for activity in Activity<FocusActivityAttributes>.activities {
            Task { await activity.end(nil, dismissalPolicy: .immediate) }
        }
    }
}
