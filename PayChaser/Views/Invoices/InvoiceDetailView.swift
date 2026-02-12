//
//  InvoiceDetailView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 12/02/26.
//

import SwiftUI
import SwiftData

struct InvoiceDetailView: View {

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let invoice: Invoice

    var body: some View {
        List {

            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(invoice.clientName)
                        .font(.title2)
                        .fontWeight(.semibold)

                    Text(formattedAmount)
                        .font(.title3)
                        .fontWeight(.bold)

                    statusBadge
                }
                .padding(.vertical, 8)
            }

            Section("Details") {
                HStack {
                    Text("Due Date")
                    Spacer()
                    Text(invoice.dueDate.formatted(date: .abbreviated, time: .omitted))
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Text("Created")
                    Spacer()
                    Text(invoice.createdAt.formatted(date: .abbreviated, time: .omitted))
                        .foregroundStyle(.secondary)
                }
            }

            if !invoice.isPaid {
                Section {
                    NavigationLink {
                                FollowUpPreviewView(invoice: invoice)
                            } label: {
                                Text("Generate Follow-up")
                                    .fontWeight(.semibold)
                            }
                }
                
                Section {
                    Button("Mark as Paid") {
                        invoice.isPaid = true
                    }
                    .foregroundColor(.green)
                }
            }

            Section {
                Button(role: .destructive) {
                    deleteInvoice()
                } label: {
                    Text("Delete Invoice")
                }
            }
        }
        .navigationTitle("Invoice")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var formattedAmount: String {
        invoice.amount.formatted(
            .currency(code: invoice.currency)
                .presentation(.standard)
        )
    }




    private var statusBadge: some View {
        Group {
            if invoice.isPaid {
                Label("Paid", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else if invoice.isOverDue {
                Label("Overdue", systemImage: "exclamationmark.circle.fill")
                    .foregroundStyle(.red)
            } else {
                Label("Pending", systemImage: "clock")
                    .foregroundStyle(.orange)
            }
        }
        .font(.subheadline)
    }

    private func deleteInvoice() {
        context.delete(invoice)
        dismiss()
    }
}
