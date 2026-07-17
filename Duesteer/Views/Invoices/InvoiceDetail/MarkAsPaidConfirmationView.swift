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

                Text(StaticContent.MarkAsPaidConfirmation.title)
                    .font(.title3)
                    .fontWeight(.semibold)
            }

            VStack(spacing: 12) {
                confirmationRow(
                    title: StaticContent.MarkAsPaidConfirmation.organizationLabel,
                    value: (invoice.companyName?.isEmpty == false) ? invoice.companyName! : StaticContent.MarkAsPaidConfirmation.notProvided
                )

                confirmationRow(title: StaticContent.MarkAsPaidConfirmation.clientLabel, value: invoice.clientName)

                confirmationRow(
                    title: StaticContent.MarkAsPaidConfirmation.invoiceLabel,
                    value: invoice.invoiceNumber.isEmpty ? StaticContent.MarkAsPaidConfirmation.notProvided : invoice.invoiceNumber
                )

                confirmationRow(title: StaticContent.MarkAsPaidConfirmation.amountLabel, value: invoice.formattedAmount)
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))

            VStack(spacing: 12) {
                Button {
                    onConfirm()
                    dismiss()
                } label: {
                    Text(StaticContent.MarkAsPaidConfirmation.confirmButton)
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
                    Text(StaticContent.MarkAsPaidConfirmation.cancelButton)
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
