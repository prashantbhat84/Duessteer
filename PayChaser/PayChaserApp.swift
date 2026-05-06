//
//  PayChaserApp.swift
//  PayChaser
//
//  Created by Prashant Bhat on 08/02/26.
//

import SwiftData
import SwiftUI

@main
struct PayChaserApp: App {
    @StateObject private var appState = AppState()
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
        }
        .modelContainer(
            for: [
                Invoice.self,
                UserSettings.self
            ]
        )
    }
}
