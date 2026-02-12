//
//  PayChaserApp.swift
//  PayChaser
//
//  Created by Prashant Bhat on 08/02/26.
//

import SwiftUI
import SwiftData

@main
struct PayChaserApp: App {
    @StateObject private var appState = AppState()
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
        }
        .modelContainer(for: [Invoice.self,UserSettings.self])
    }
}
