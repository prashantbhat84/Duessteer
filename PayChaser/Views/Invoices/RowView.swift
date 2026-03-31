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
                    Text(StaticContent.RowView.archived)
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

            if state.daysOverdue > 0 && invoice.paidAt == nil  {
                Text("\(state.daysOverdue) day\(state.daysOverdue == 1 ? "" : "s") overdue")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(invoice.deletedAt == nil ? .red : .secondary)
            }
            if invoice.deletedAt == nil {
                Text(currentStageText)
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            

            if invoice.paidAt != nil {
                if let next = state.nextRecommendedStage {
                    Text("\(StaticContent.RowView.next) \(StaticContent.InvoiceList.invoiceMarkedComplete)")
                        .font(.footnote)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding(.vertical, 4)
       
    }

    private var currentStageText: String {
        if invoice.paidAt != nil {
            return StaticContent.InvoiceList.invoiceMarkedComplete
        }
        return "\(StaticContent.RowView.stage) \(stageTitle(invoice.escalationStage))"
    }

    private func stageTitle(_ stage: EscalationStage) -> String {
        switch stage {
        case .awaitingPayment:
            return StaticContent.RowView.awaitingPayment
        case .friendlyReminder:
            return StaticContent.RowView.friendlyReminder
        case .firmReminder:
            return StaticContent.RowView.firmReminder
        case .finalNotice:
            return StaticContent.RowView.finalNotice
        case .formalDemandLetter:
            return StaticContent.RowView.formalDemandLetter
        case .externalAction:
            return StaticContent.RowView.externalAction
        case .paid:
            return StaticContent.EscalationStage.paid
        }
    
    }
}
    
