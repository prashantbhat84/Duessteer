import Foundation
import UserNotifications
import SwiftUI

/// A singleton notification center delegate used to handle notification delivery and responses.
final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()

    private override init() { super.init() }

    // Called when a notification is delivered while the app is in the foreground.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Present banner/sound/badge even when app is in foreground, adjust as needed.
        
        completionHandler([])
    }

    // Called when the user interacts with a notification (tap, action, etc.).
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        // Handle routing based on response.notification.request.content.userInfo if needed.
        print("notification tapped")
        print(response.notification.request.identifier)
        completionHandler()
    }
}
