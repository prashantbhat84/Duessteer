//
//  NotificationNavigationRouter.swift
//  Duesteer
//
//  Created by Prashant Bhat on 03/07/26.
//


import Foundation
import Observation

@MainActor
@Observable
final class NotificationNavigationRouter {

    static let shared = NotificationNavigationRouter()

    private enum StorageKey {
        static let pendingInvoiceId =
            "notification.pendingInvoiceId"
    }

    private(set) var pendingInvoiceId: UUID?

    private init() {
        restorePendingInvoice()
    }

    func openInvoice(invoiceId: UUID) {
        NotificationFlowLog.log(
            "router.openInvoice: setting pendingInvoiceId=\(invoiceId)"
        )
        pendingInvoiceId = invoiceId

        UserDefaults.standard.set(
            invoiceId.uuidString,
            forKey: StorageKey.pendingInvoiceId
        )
    }

    func clearPendingInvoice() {
        pendingInvoiceId = nil

        UserDefaults.standard.removeObject(
            forKey: StorageKey.pendingInvoiceId
        )
    }

    private func restorePendingInvoice() {
        guard
            let value = UserDefaults.standard.string(
                forKey: StorageKey.pendingInvoiceId
            ),
            let invoiceId = UUID(uuidString: value)
        else {
            return
        }

        pendingInvoiceId = invoiceId
    }
}

enum NotificationUserInfoKey {
    static let invoiceId = "invoiceId"
}
