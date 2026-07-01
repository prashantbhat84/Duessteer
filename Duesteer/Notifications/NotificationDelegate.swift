import Foundation
import SwiftUI
import UserNotifications

/// A singleton notification center delegate used to handle notification delivery and responses.
final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()

    override private init() {
        super.init()
    }

    /// Called when a notification is delivered while the app is in the foreground.
    func userNotificationCenter(
        _: UNUserNotificationCenter,
        willPresent _: UNNotification,
        withCompletionHandler completionHandler:
        @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Present banner/sound/badge even when app is in foreground, adjust as needed.

        completionHandler([])
    }

    /// Called when the user interacts with a notification (tap, action, etc.).
    func userNotificationCenter(
        _: UNUserNotificationCenter,
        didReceive _: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        completionHandler()
    }
}
