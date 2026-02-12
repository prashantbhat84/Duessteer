//
//  InvoiceRowView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 12/02/26.
//

import SwiftUI
import SwiftData

struct InvoiceRowView: View {

    let invoice: Invoice

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            HStack {
                Text(invoice.clientName)
                    .font(.headline)

                Spacer()

                Text(invoice.amount.formatted(.currency(code: invoice.currency)))
                    .fontWeight(.semibold)

            }

            HStack {
                Text("Due \(invoice.dueDate.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Spacer()

                if invoice.isPaid {
                    Text("Paid")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.green.opacity(0.2))
                        .foregroundColor(.green)
                        .clipShape(Capsule())
                } else if invoice.isOverDue {
                    Text("Overdue")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.red.opacity(0.2))
                        .foregroundColor(.red)
                        .clipShape(Capsule())
                }
            }
        }
        .padding(.vertical, 6)
    }
}
