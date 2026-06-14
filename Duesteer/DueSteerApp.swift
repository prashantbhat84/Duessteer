//
//  PayChaserApp.swift
//  PayChaser
//
//  Created by Prashant Bhat on 08/02/26.
//

import SwiftData
import SwiftUI
import UserNotifications

@main
struct DueSteerApp: App {
    @StateObject private var appState = AppState()
    @State private var userViewModel = UserViewModel()
    init() {
        // temp code to be removed
//        UserDefaults.standard.set(
//              "Prashant",
//              forKey: "senderName"
//          )
        UNUserNotificationCenter.current().delegate =
            NotificationDelegate.shared
    }
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environment(userViewModel)
        }
        .modelContainer(
            for: [
                Invoice.self,
                UserSettings.self,
            ]
        )
    }
}
