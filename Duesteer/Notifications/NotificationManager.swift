//
//  NotificationTestManager.swift
//  PayChaser
//
//  Created by Prashant Bhat on 10/05/26.
//


import Foundation
import UserNotifications
import Combine

@MainActor
final class NotificationManager: NSObject, ObservableObject {
    

    static let shared = NotificationManager()

    private override init() {
        super.init()
    }
    func hasPermission(
        completion: @escaping (Bool) -> Void
    ) {

        UNUserNotificationCenter.current()
            .getNotificationSettings { settings in

                completion(
                    settings.authorizationStatus == .authorized
                )
            }
    }
    
    func requestPermissionIfNeeded() {

        UNUserNotificationCenter.current()
            .getNotificationSettings { settings in

                
                switch settings.authorizationStatus {

                case .notDetermined:
                    Task { @MainActor in
                        await self.requestPermission()
                    }

                default:
                    break
                }
            }
    }
    func ensurePermission() async -> Bool {

        let settings = await UNUserNotificationCenter.current()
            .notificationSettings()

        switch settings.authorizationStatus {

        case .authorized:
            return true

        case .notDetermined:
            return await requestPermission()

        default:
            return false
        }
    }
    
    func requestPermission() async -> Bool {

        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(
                    options: [.alert, .sound, .badge]
                )
        } catch {
            return false
        }
    }
    func schedule(
            identifier: String,
            title: String,
            body: String,
            fireDate: Date
        ) {

            let content = UNMutableNotificationContent()

            content.title = title
            content.body = body
            content.sound = .default

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute],
                from: fireDate
            )

            let trigger = UNCalendarNotificationTrigger(
                dateMatching: components,
                repeats: false
            )

            let request = UNNotificationRequest(
                identifier: identifier,
                content: content,
                trigger: trigger
            )

            UNUserNotificationCenter.current()
                .add(request)
//            self.printPendingNotifications()
        }

        func cancel(identifier: String) {

            UNUserNotificationCenter.current()
                .removePendingNotificationRequests(
                    withIdentifiers: [identifier]
                )
//            self.printPendingNotifications()
        }
    func printPendingNotifications() {

        UNUserNotificationCenter.current()
            .getPendingNotificationRequests { requests in

                print("🔔 Pending Notifications: \(requests.count)")

                for request in requests {

                    print("ID: \(request.identifier)")
                    print("Title: \(request.content.title)")
                }
            }
    }
    func cancelAllNotifications(
        for invoiceId: UUID
    ) {

        UNUserNotificationCenter.current()
            .getPendingNotificationRequests { requests in

                let identifiers = requests
                    .map(\.identifier)
                    .filter {
                        $0.hasPrefix(invoiceId.uuidString)
                    }

                UNUserNotificationCenter.current()
                    .removePendingNotificationRequests(
                        withIdentifiers: identifiers
                    )

                print(
                    "Removed \(identifiers.count) notifications"
                )
            }
    }

    func scheduleTestNotification() {

        let content = UNMutableNotificationContent()

        content.title = "PayChaser Test"
        content.body = "This is a local notification test."
        content.sound = .default

        // Fires after 60 seconds
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: 60,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current()
            .add(request) { error in

                if let error {
                    print("Notification Error:", error)
                } else {
                    print("Notification Scheduled")
                }
            }
    }
}

