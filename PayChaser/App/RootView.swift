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
   

//    private func evaluateInitialRoute() {
//        if settings.isEmpty {
//            appState.route = .setup
//        } else if settings.first?.senderName.isEmpty == true   {
//            appState.route = .setup
//        } else {
//            appState.route = .invoices
//        }
//    }
    private func evaluateInitialRoute() {

        let settings = UserSettingsStore.shared
            .getOrCreate(context: context)

        let hasName = !settings.senderName
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            .isEmpty

        appState.route = hasName
            ? .invoices
            : .setup
    }

    var body: some View {
        NavigationStack {
            switch appState.route {
            case .setup:
                SetupView()
//               EscalationDebugView()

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
