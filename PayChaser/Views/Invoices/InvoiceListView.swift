//
//  InvoiceListView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 10/02/26.
//

import SwiftUI
import SwiftData

struct InvoiceListView: View {

    @Query(sort: \Invoice.createdAt, order: .reverse)
    private var invoices: [Invoice]

    var body: some View {
        Group {
            if invoices.isEmpty {
                EmptyInvoiceStateView()
            } else {
                List(invoices) { invoice in
                    Text(invoice.clientName)
                }
            }
        }
        .navigationTitle("Invoices")
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    // TODO: Navigate to Settings
                } label: {
                    Image(systemName: "gearshape")
                }
            }
        }
    }
}

#Preview {
    InvoiceListView()
        .modelContainer(for: Invoice.self)
}

