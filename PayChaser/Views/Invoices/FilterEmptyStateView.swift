//
//  FilterEmptyStateView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 12/02/26.
//

import SwiftUI

struct FilterEmptyStateView: View {

    let filter: InvoiceFilter

    var body: some View {
        VStack(spacing: 16) {

            Image(systemName: iconName)
                .font(.system(size: 40))
                .foregroundStyle(.secondary)

            Text(title)
                .font(.headline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    private var title: String {
        switch filter {
        case .overdue:
            return "No overdue invoices 🎉"
        case .paid:
            return "No paid invoices yet."
        case .all:
            return "No invoices found."
        }
    }

    private var iconName: String {
        switch filter {
        case .overdue:
            return "checkmark.seal"
        case .paid:
            return "tray"
        case .all:
            return "doc.text"
        }
    }
}
