//
//  RootView.swift
//  DueSteer
//
//  Created by Prashant Bhat on 10/02/26.
//

import SwiftData
import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appState: AppState

    @Environment(UserViewModel.self)
    private var userViewModel

    @Environment(AppConfigViewModel.self)
    private var appConfigViewModel

    private var hasCompletedSetup: Bool {
        let hasName = !userViewModel.senderName
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty

        let hasEmail = !userViewModel.email
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty

        return hasName && hasEmail
    }

    @MainActor
    private func syncRouteWithUserState() {
        appState.route = hasCompletedSetup ? .invoices : .setup
    }

    var body: some View {
        NavigationStack {
            switch appState.route {
            case .launching:
                ProgressView()

            case .setup:
                SetupView()

            case .invoices:
                InvoiceListView()

            default:
                EmptyView()
            }
        }
        .task {
            syncRouteWithUserState()
        }
        .onChange(of: hasCompletedSetup) { _, _ in
            syncRouteWithUserState()
        }
        .task {
            await loadRemoteConfig()
        }
    }

    private func loadRemoteConfig() async {
        do {
            let config = try await SupabaseManager.shared.getConfig()
            await MainActor.run {
                appConfigViewModel.load(config: config)
            }
        } catch {
            let attributes: [String: String] = [
                "error": String(describing: error),
                "localizedDescription": error.localizedDescription,
            ]

            AnalyticsManager.shared.logError(
                "unable to load configs",
                attributes: attributes
            )
        }
    }
}
