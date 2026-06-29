//
//  MarkAsPaidConfirmationView.swift
//  Duesteer
//
//  Created by Prashant Bhat on 26/06/26.
//


import SwiftUI

struct MarkAsPaidConfirmationView: View {
    let invoice: Invoice
    let onConfirm: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {

            Capsule()
                .fill(Color.secondary.opacity(0.3))
                .frame(width: 40, height: 5)
                .padding(.top, 8)

            VStack(spacing: 12) {
                Image(systemName: StaticContent.paywall.featureImage)
                    .font(.system(size: 42))
                    .foregroundStyle(.green)

                Text("Mark invoice as paid?")
                    .font(.title3)
                    .fontWeight(.semibold)

                Text("This stops future reminders for this invoice" )
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            VStack(spacing: 12) {
                confirmationRow(title: "Client", value: invoice.clientName)

                confirmationRow(
                    title: "Invoice",
                    value: invoice.invoiceNumber.isEmpty ? "Not provided" : invoice.invoiceNumber
                )

                confirmationRow(title: "Amount", value: invoice.formattedAmount)
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))

            VStack(spacing: 12) {
                Button {
                    onConfirm()
                    dismiss()
                } label: {
                    Text("Yes, Mark as Paid")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                Button {
                    dismiss()
                } label: {
                    Text("Cancel")
                        .fontWeight(.medium)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
        }
        .padding()
      
    }

    private func confirmationRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }
}
