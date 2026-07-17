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
                Text(invoice.displayName)
                    .font(.headline)

                if invoice.deletedAt != nil {
                    StatusBadge(
                        title: StaticContent.InvoiceList.invoiceArchived,
                        color: .orange
                    )
                }

                Spacer()

                Text(AppCurrency.format(invoice.amount, code: invoice.currency))
                    .font(.headline)
            }

            if state.daysOverdue > 0 && invoice.paidAt == nil
                && invoice.deletedAt == nil
            {
                Text(
                    StaticContent.RowView.daysOverdue(noOfDays: state.daysOverdue)
                )
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(invoice.deletedAt == nil ? .red : .secondary)
            }
            if invoice.deletedAt == nil && !invoice.isPaused
                && invoice.paidAt == nil
            {
                Text(currentStageText)
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }

            if invoice.paidAt != nil {
                StatusBadge(
                    title: StaticContent.InvoiceList.invoiceMarkedComplete,
                    color: .green
                )
            }
            if invoice.isPaused && invoice.paidAt == nil
                && invoice.deletedAt == nil
            {
                let pauseReasonText: String = {
                    // Try to render a friendly description for the pause reason.
                    // If `pauseReasonRaw` is an enum with a `rawValue`, prefer that; otherwise fall back to `String(describing:)`.
                    if let reason = invoice.pauseReason {
                        return reason.shortLabel
                    } else {
                        return StaticContent.RowView.unknownReason
                    }
                }()
                HStack(spacing: 4) {
                    Image(systemName: StaticContent.RowView.pauseIcon)
                        .foregroundColor(.orange)
                    Text(StaticContent.RowView.paused)
                        .foregroundColor(.orange)
                    Text(StaticContent.RowView.afterStage(displayName: state.currentStage.displayName))
                    Text(StaticContent.RowView.pauseReasonParenthetical(text: pauseReasonText.capitalized))
                        .foregroundColor(.gray)
                }
                .font(.footnote)

            }
        }
        .padding(.vertical, 4)
    }

    private var currentStageText: String {
        if(state.daysOverdue<=0){
            return StaticContent.RowView.awaitingDueDate
        }
        if invoice.paidAt != nil {
            return StaticContent.InvoiceList.invoiceMarkedComplete
        }
        return
            "\(StaticContent.RowView.stage) \(stageTitle(invoice.escalationStage)) \(stageStatus())"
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
    private func stageStatus() -> String {
        // Ready to escalate when overdue, not paid, not deleted, and can escalate
        if invoice.paidAt == nil && invoice.deletedAt == nil && state.canEscalate && state.daysOverdue > 0 {
            return StaticContent.RowView.readyToFollowUp
        }
        // Waiting when overdue but cannot escalate yet
        if invoice.paidAt == nil && invoice.deletedAt == nil && !state.canEscalate && state.daysOverdue > 0 {
            return StaticContent.RowView.waitingForReply
        }
        // Not yet due when daysOverdue is zero or negative
        if invoice.paidAt == nil && invoice.deletedAt == nil && state.daysOverdue <= 0 {
            return StaticContent.RowView.notYetDueParenthetical
        }
        // Default fallback for any other state
        return ""
    }
}

