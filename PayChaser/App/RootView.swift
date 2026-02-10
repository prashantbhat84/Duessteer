//
//  RootView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 10/02/26.
//
import SwiftUI

struct RootView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationStack {
            switch appState.route {
            case .welcome:
                WelcomeView()

            case .invoices:
                InvoiceListView()
                }
            }
        }
    }


