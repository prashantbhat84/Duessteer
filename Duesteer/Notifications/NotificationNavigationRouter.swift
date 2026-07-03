//
//  NotificationNavigationRouter.swift
//  Duesteer
//
//  Created by Prashant Bhat on 03/07/26.
//


import Foundation
import Observation

@Observable
final class NotificationNavigationRouter {

    static let shared = NotificationNavigationRouter()

    private init() {}

    var pendingInvoiceId: UUID?

    func openInvoice(invoiceId: UUID) {
        pendingInvoiceId = invoiceId
    }

    func clearPendingInvoice() {
        pendingInvoiceId = nil
    }
}

enum NotificationUserInfoKey {
    static let invoiceId = "invoiceId"
}