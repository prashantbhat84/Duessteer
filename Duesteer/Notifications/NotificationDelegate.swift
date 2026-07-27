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
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        guard
            response.actionIdentifier ==
                UNNotificationDefaultActionIdentifier
        else {
            completionHandler()
            return
        }

        let userInfo =
            response.notification.request.content.userInfo

        guard
            let invoiceIdString =
                userInfo[NotificationUserInfoKey.invoiceId] as? String,
            let invoiceId = UUID(uuidString: invoiceIdString)
        else {
            
            completionHandler()
            return
        }

        Task { @MainActor in
            NotificationNavigationRouter.shared.openInvoice(
                invoiceId: invoiceId
            )

            completionHandler()
        }
    }
}
