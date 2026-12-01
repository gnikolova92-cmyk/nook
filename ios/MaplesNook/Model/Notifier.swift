import Foundation
import UserNotifications

/// Local notification for when a round or break ends while the app is in the background.
enum Notifier {
    private static let id = "maples-nook.round-end"

    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    static func schedule(_ kind: RunKind, after seconds: Double) {
        cancel()
        guard seconds > 0 else { return }
        let content = UNMutableNotificationContent()
        switch kind {
        case .focus:
            content.title = "Round complete!"
            content.body = "Maple is doing happy hops. Come collect your treats."
        case .rest:
            content.title = "Break's over"
            content.body = "Maple is ready when you are."
        }
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    static func cancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }
}
