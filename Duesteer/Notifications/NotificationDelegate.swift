import Foundation
import SwiftUI
import UserNotifications

/// A singleton notification center delegate used to handle notification delivery and responses.
final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()
    
    private override init() { super.init() }
    
    // Called when a notification is delivered while the app is in the foreground.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler:
        @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Present banner/sound/badge even when app is in foreground, adjust as needed.
        
        //        completionHandler([])
#if DEBUG
        completionHandler([.banner, .list, .sound, .badge])
#else
        completionHandler([])
#endif
    }
    
    // Called when the user interacts with a notification (tap, action, etc.).
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        completionHandler()
    }
}
