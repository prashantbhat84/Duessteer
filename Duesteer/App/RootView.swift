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
    @Environment(\.modelContext) private var context

    private func evaluateInitialRoute() {

        guard
            let settings = UserSettingsStore.shared
                .getOrCreate(context: context)
        else {
            appState.route = .setup
            return
        }

        let hasName = !settings.senderName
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
    }
}
