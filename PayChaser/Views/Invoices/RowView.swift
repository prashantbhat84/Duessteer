//
//  InvoiceRowView.swift
//  PayChaser
//

import SwiftUI

struct InvoiceRowView: View {

    let invoice: Invoice
    let state: RecoveryState

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            HStack {

                Text(invoice.clientName)
                    .font(.headline)

                if invoice.deletedAt != nil {
                    Text("Archived")
                        .font(.caption2)
                        .fontWeight(.medium)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.secondary.opacity(0.15))
                        .foregroundStyle(.secondary)
                        .clipShape(Capsule())
                }

                Spacer()

                Text(invoice.amount, format: .currency(code: invoice.currency))
                    .font(.headline)
            }

            if state.daysOverdue > 0 && invoice.paidAt == nil {
                Text("\(state.daysOverdue) days overdue")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.red)
            }

            Text(currentStageText)
                .font(.footnote)
                .foregroundColor(.secondary)

            if invoice.paidAt != nil {
                if let next = state.nextRecommendedStage {
                    Text("Next: \(stageTitle(next))")
                        .font(.footnote)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var currentStageText: String {
        if invoice.paidAt != nil {
            return "Stage: Completed"
        }
        return "Stage: \(stageTitle(invoice.escalationStage))"
    }

    private func stageTitle(_ stage: EscalationStage) -> String {
        switch stage {
        case .awaitingPayment:
            return "Awaiting Payment"
        case .friendlyReminder:
            return "Friendly Reminder Sent"
        case .firmReminder:
            return "Firm Reminder Sent"
        case .finalNotice:
            return "Final Notice Sent"
        case .formalDemandLetter:
            return "Formal Demand Issued"
        case .externalAction:
            return "External Action Suggested"
        }
    }
}
