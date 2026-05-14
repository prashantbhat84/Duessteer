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
    
    func requestPermissionIfNeeded() {

        UNUserNotificationCenter.current()
            .getNotificationSettings { settings in

                
                switch settings.authorizationStatus {

                case .notDetermined:
                    self.requestPermission()

                default:
                    break
                }
            }
    }
    func requestPermission() {

        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in

                if let error {
                    print("Permission Error:", error)
                    return
                }

                print("Permission granted:", granted)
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

