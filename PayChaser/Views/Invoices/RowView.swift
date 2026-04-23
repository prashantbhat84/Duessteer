//
//  RowView.swift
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
//                    Text("\(StaticContent.InvoiceList.invoiceArchived)")
//                        .font(.caption)
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.orange.opacity(0.15))
//                        .foregroundColor(.orange)
//                        .cornerRadius(6)
                    StatusBadge(title: StaticContent.InvoiceList.invoiceArchived, color: .orange)
                }

                Spacer()

                Text(invoice.amount, format: .currency(code: invoice.currency))
                    .font(.headline)
            }

            if state.daysOverdue > 0 && invoice.paidAt == nil && invoice.deletedAt == nil {
                Text("\(state.daysOverdue) day\(state.daysOverdue == 1 ? "" : "s") overdue")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(invoice.deletedAt == nil ? .red : .secondary)
            }
            if invoice.deletedAt == nil && !invoice.isPaused && invoice.paidAt == nil {
                Text(currentStageText)
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }

            if invoice.paidAt != nil  {
//                Text("\(StaticContent.RowView.next) \(StaticContent.InvoiceList.invoiceMarkedComplete)")
//                    .font(.footnote)
//                    .foregroundColor(.blue)
//                Text("\( StaticContent.InvoiceList.invoiceMarkedComplete)")
//                    .font(.caption)
//                    .padding(.horizontal, 8)
//                    .padding(.vertical,4)
//                    .background(Color.green.opacity(0.15))
//                    .foregroundColor(.green)
//                    .cornerRadius(6)
                StatusBadge(title: StaticContent.InvoiceList.invoiceMarkedComplete, color: .green)
            }
            if invoice.isPaused && invoice.paidAt == nil && invoice.deletedAt == nil {
                let pauseReasonText: String = {
                    // Try to render a friendly description for the pause reason.
                    // If `pauseReasonRaw` is an enum with a `rawValue`, prefer that; otherwise fall back to `String(describing:)`.
                    if let reason = invoice.pauseReasonRaw {
                        if let rawRepresentable = reason as? any RawRepresentable, let raw = rawRepresentable.rawValue as? String {
                            return raw.capitalized
                        } else {
                            return String(describing: reason)
                        }
                    } else {
                        return "Unknown reason"
                    }
                }()
                Text("\(Text("\(Image(systemName: "pause.circle.fill")) Paused").foregroundColor(.orange)) after \(state.currentStage.displayName) (\(Text(pauseReasonText.capitalized).foregroundColor(.gray)))")
                    .font(.footnote)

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
        case .paused:
            return StaticContent.EscalationStage.paused
        }
    }
}
