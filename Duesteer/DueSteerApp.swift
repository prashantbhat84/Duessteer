//
//  PayChaserApp.swift
//  PayChaser
//
//  Created by Prashant Bhat on 08/02/26.
//

import SwiftData
import SwiftUI
import UserNotifications
import PostHog

@main
struct DueSteerApp: App {
    @StateObject private var appState = AppState()
    @State private var userViewModel = UserViewModel()
    @State private var appConfigViewModel = AppConfigViewModel()
    @State private var subscriptionManager = SubscriptionManager()
    init() {
        AnalyticsManager.shared.configure()
        UNUserNotificationCenter.current().delegate =
            NotificationDelegate.shared

    }
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.light)
                .environmentObject(appState)
                .environment(userViewModel)
                .environment(appConfigViewModel)
                .environment(subscriptionManager)
        }
        .modelContainer(
            for: [
                Invoice.self,
                UserSettings.self,
            ]
        )
    }
}
