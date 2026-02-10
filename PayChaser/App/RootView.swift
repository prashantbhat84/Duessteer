//
//  RootView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 10/02/26.
//
import SwiftUI

enum AppRoute {
    case welcome
    case invoices
}
//
struct RootView: View {
    @State private var route: AppRoute = .welcome

    var body: some View {
        NavigationStack {
            switch route {
            case .welcome:
                WelcomeView(
                    onContinueAsGuest: {
                        route = .invoices
                    }
                )

            case .invoices:
                InvoiceListView()
                }
            }
        }
    }


