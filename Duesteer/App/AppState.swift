//
//  AppState.swift
//  PayChaser
//
//  Created by Prashant Bhat on 10/02/26.
//

import Combine
import SwiftUI

enum AppRoute: Hashable {
    case launching
    case setup
    case invoices
    case escalationLadder(Invoice)
    case externalHelp(Invoice)
}

final class AppState: ObservableObject {
    @Published var route: AppRoute = .launching
}
