//
//  RecoveryHistoryCard.swift
//  PayChaser
//
//  A compact summary of how many times this invoice has been disputed
//  and how many payment promises the client has broken.
//

import SwiftUI

struct RecoveryHistoryCard: View {
    let disputeCount: Int
    let brokenPromiseCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(
                StaticContent.InvoiceDetail.recoveryHistoryTitle,
                systemImage: StaticContent.InvoiceDetail.recoveryHistoryImage
            )
            .font(.subheadline)
            .fontWeight(.bold)
            .foregroundColor(.primary)

            HStack(spacing: 12) {
                if disputeCount > 0 {
                    metric(
                        value: disputeCount,
                        label: StaticContent.InvoiceDetail
                            .recoveryHistoryDisputesLabel(count: disputeCount),
                        systemImage: StaticContent.InvoiceDetail
                            .recoveryHistoryDisputesImage
                    )
                }

                if brokenPromiseCount > 0 {
                    metric(
                        value: brokenPromiseCount,
                        label: StaticContent.InvoiceDetail
                            .recoveryHistoryBrokenPromisesLabel(
                                count: brokenPromiseCount
                            ),
                        systemImage: StaticContent.InvoiceDetail
                            .recoveryHistoryBrokenPromisesImage
                    )
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.orange.opacity(0.2), lineWidth: 1)
        )
    }

    private func metric(
        value: Int,
        label: String,
        systemImage: String
    ) -> some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundColor(.orange)

            VStack(alignment: .leading, spacing: 2) {
                Text("\(value)")
                    .font(.headline)
                    .foregroundColor(.primary)
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.08))
        .cornerRadius(10)
    }
}
