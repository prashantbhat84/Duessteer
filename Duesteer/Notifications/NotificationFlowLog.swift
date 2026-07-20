//
//  NotificationFlowLog.swift
//  Duesteer
//
//  TEMPORARY diagnostic logging for the notification-tap → invoice-detail flow.
//  ⚠️ Remove before shipping. Every line is prefixed with a millisecond-precision
//  timestamp so the ordering of tap → reconcile → save → navigate → detail render
//  can be verified from the Xcode console.
//

import Foundation

enum NotificationFlowLog {
    private static let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss.SSS"
        return formatter
    }()

    static func log(_ message: @autoclosure () -> String) {
        #if DEBUG
        let timestamp = formatter.string(from: Date())
        print("🔔[NotifFlow \(timestamp)] \(message())")
        #endif
    }
}
