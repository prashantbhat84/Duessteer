//
//  AppState.swift
//  PayChaser
//
//  Created by Prashant Bhat on 10/02/26.
//

import SwiftUI
import Combine

enum AppRoute {
    case welcome
    case invoices
}

final class AppState: ObservableObject {
    @Published var route: AppRoute = .welcome

    // Later:
    // @Published var isAuthenticated = false
    // @Published var isGuest = true
}


