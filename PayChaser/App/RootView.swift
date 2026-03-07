//
//  RootView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 10/02/26.
//
import SwiftUI
import SwiftData

struct RootView: View {
    @EnvironmentObject var appState: AppState
    @Query private var settings: [AppSettings]
    @Environment(\.modelContext) private var context
    
    private func evaluateInitialRoute() {
        if settings.isEmpty {
            appState.route = .setup
        } else if settings.first?.senderName.isEmpty == true {
            appState.route = .setup
        } else {
            appState.route = .invoices
        }
    }



    var body: some View {
        NavigationStack{
            switch appState.route {
            case .setup:
                 SetupView()
//               EscalationDebugView()
                
            case .invoices:
                InvoiceListView()
            }
        }
        .onAppear {
            evaluateInitialRoute()
        }
    }

}


