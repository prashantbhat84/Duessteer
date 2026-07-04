//
//  NotificationTestManager.swift
//  PayChaser
//
//  Created by Prashant Bhat on 10/05/26.
//

import Combine
import Foundation
import UserNotifications
import SwiftUI

@MainActor
final class NotificationManager: NSObject, ObservableObject {
    @Environment(UserViewModel.self)
    private var userViewModel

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
        fireDate: Date,
        invoiceId: UUID
    ) {
        guard fireDate > Date() else {
           
            AnalyticsManager.shared.capture(.overDueInvoiceProtection,properties: [
                StaticContent.InvoiceList.emailLabel : userViewModel.email,
                NotificationUserInfoKey.invoiceId:invoiceId.uuidString
                
            ])
               return
           }
        let content = UNMutableNotificationContent()

        content.title = title
        content.body = body
        content.sound = .default

        content.userInfo = [
            NotificationUserInfoKey.invoiceId:
                invoiceId.uuidString
        ]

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
    }

    func cancel(identifier: String) {

        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(
                withIdentifiers: [identifier]
            )
    }
    func printPendingNotifications() {

        UNUserNotificationCenter.current()
            .getPendingNotificationRequests { requests in

                print(StaticContent.NotificationManager.pendingNotificationsLog(count: requests.count))

                for request in requests {

                    print(StaticContent.NotificationManager.notificationIdentifierLog(identifier: request.identifier))
                    print(StaticContent.NotificationManager.notificationTitleLog(title: request.content.title))
                }
            }
    }
    func cancelAllNotifications(
        for invoiceId: UUID
    ) {

        UNUserNotificationCenter.current()
            .getPendingNotificationRequests { requests in

                let identifiers =
                    requests
                    .map(\.identifier)
                    .filter {
                        $0.hasPrefix(invoiceId.uuidString)
                    }

                UNUserNotificationCenter.current()
                    .removePendingNotificationRequests(
                        withIdentifiers: identifiers
                    )

                print(
                    StaticContent.NotificationManager.removedNotificationsLog(count: identifiers.count)
                )
            }
    }
}
