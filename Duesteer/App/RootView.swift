//
//  RootView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 10/02/26.
//
import SwiftData
import SwiftUI

struct RootView: View {
    @EnvironmentObject var appState: AppState
    @Environment(UserViewModel.self) private var userViewModel
    @Environment(AppConfigViewModel.self) private var appConfigViewModel
    
    

    private func evaluateInitialRoute() {
       
        let hasName = !userViewModel.senderName
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            .isEmpty

        appState.route =
            hasName
            ? .invoices
            : .setup
    }
    

    var body: some View {
        NavigationStack {
            switch appState.route {
            case .setup:
                SetupView()
            case .invoices:
                InvoiceListView()

            default:
                EmptyView()
            }
        }
        .task {
            evaluateInitialRoute()
        }
        .task {
            do {
                let config = try await SupabaseManager.shared.getConfig()
                appConfigViewModel.load(config: config)
            } catch {
                let attributes: [String: String] = [
                    "error": String(describing: error),
                    "localizedDescription": error.localizedDescription,
                ]
                AnalyticsManager.shared.logError("unable to load configs",attributes: attributes)
            }
        }
    }
}
