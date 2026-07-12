import SwiftUI

struct StatusHeaderView: View {
    let invoice: Invoice
    let state: RecoveryState

    private var dueStatus: (text: String, color: Color) {
        let daysUntilDue =
            Calendar.current.dateComponents(
                [.day],
                from: Date(),
                to: invoice.dueDate
            ).day ?? 0

        if state.daysOverdue > 0 {
            return ("\(state.daysOverdue) \(StaticContent.EscalationLadder.daysOverdue)", .red)
        }

        switch daysUntilDue {
        case 0:
            return (StaticContent.EscalationLadder.paymentDueToday, .orange)
        case 1:
            return (StaticContent.EscalationLadder.paymentDueTomm, .blue)
        case 2...7:
            return (StaticContent.EscalationLadder.dueMessage(indicator: true, value: String(daysUntilDue)), .blue)
        default:
            return (
                StaticContent.EscalationLadder.dueMessage(
                    indicator: false,
                    value: String(
                        invoice.dueDate.formatted(date: .abbreviated, time: .omitted)
                    )
                ),
                Color.blue
            )
        }
    }
    private var dueHeadline: String {
        let today = Calendar.current.startOfDay(for: Date())
        let dueDate = Calendar.current.startOfDay(for: invoice.dueDate)

        let daysUntilDue =
            Calendar.current.dateComponents(
                [.day],
                from: today,
                to: dueDate
            ).day ?? 0

        if state.daysOverdue > 0 {
            return "\(state.daysOverdue) \(StaticContent.EscalationLadder.daysOverdue)"
        }

        switch daysUntilDue {
        case 0:
            return StaticContent.EscalationLadder.paymentDueToday
        case 1:
            return StaticContent.EscalationLadder.paymentDueTomm
        case 2...7:
            return StaticContent.EscalationLadder.dueMessage(indicator: true, value: String(daysUntilDue))
        default:
            return  StaticContent.EscalationLadder.notDueInvoice
        }
    }
    private var nextAvailableText: String? {
        guard invoice.paidAt == nil,
              invoice.deletedAt == nil,
              state.status == .waiting,
              let nextDate = state.nextAvailableDate
        else {
            return nil
        }

        if invoice.isPaused {
            return StaticContent.StatusHeader.resumesAfter(dateText: nextDate.formatted(date: .abbreviated, time: .shortened))
        }

        if state.currentStage == .formalDemandLetter {
            return StaticContent.StatusHeader.deadline(dateText: nextDate.formatted(date: .abbreviated, time: .shortened))
        }

        if state.daysOverdue > 0 {
            return StaticContent.StatusHeader.nextFollowUpOn(
                dateText: nextDate.formatted(date: .abbreviated, time: .omitted),
                timeText: nextDate.formatted(date: .omitted, time: .shortened)
            )
        }

        return nil
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    VStack(alignment: .leading, spacing: 4) {
                        let companyName = invoice.companyName?
                            .trimmingCharacters(in: .whitespacesAndNewlines)
                        let hasCompanyName = !(companyName ?? "").isEmpty

                        if let companyName, hasCompanyName {
                            Text(companyName)
                                .font(.headline)
                                .fontWeight(.bold)
                        }

                        Text(invoice.clientName)
                            .font(hasCompanyName ? .subheadline : .headline)
                            .fontWeight(hasCompanyName ? .regular : .bold)
                            .foregroundStyle(
                                hasCompanyName ? .secondary : .primary
                            )
                    }

                    Text(invoice.formattedAmount)
                        .font(.largeTitle)
                        .bold()

                    HStack(spacing: 8) {
                        Text("\(StaticContent.invoiceNumber) \(invoice.invoiceNumber)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        StatusBadge(
                            title: invoice.clientType.rawValue,
                            color: .blue
                        )
                    }
                }

                Spacer()
            }
            if invoice.isPaused && invoice.deletedAt == nil
                && invoice.paidAt == nil
            {
                VStack(alignment: .leading, spacing: 4) {
                    Text(StaticContent.EscalationEvent.invoiceEscalationPaused)
                        .font(.headline)
                        .foregroundColor(.primary)

                    if let reason = invoice.pauseReason {
                        let untilText =
                            invoice.pauseUntil.map { date in
                                StaticContent.StatusHeader.untilDate(
                                    dateText: date.formatted(
                                        date: .abbreviated,
                                        time: .omitted
                                    )
                                )
                            } ?? ""
                        Text(reason.displayText + untilText)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
            } else if state.daysOverdue <= 0 && invoice.paidAt == nil
                && invoice.deletedAt == nil
            {

                Text(dueHeadline)
                    .font(.title3)
                    .bold()
                    .foregroundStyle(urgencyColor)
                if !Calendar.current.isDateInToday(invoice.dueDate) {
                    StatusBadge(
                        title: invoice.dueDate.formatted(
                            date: .abbreviated,
                            time: .omitted
                        ),
                        color: dueStatus.color
                    )
                }

            } else if invoice.paidAt == nil && state.daysOverdue > 0
                && invoice.deletedAt == nil
            {
                
                Text(
//                    "\(state.daysOverdue) \(StaticContent.rowView.daysOverdue())"
                    StaticContent.RowView.daysOverdue(noOfDays: Int(state.daysOverdue))
                )
                .font(.title3)
                .bold()
                .foregroundStyle(urgencyColor)
                if let nextAvailableText {
                    Text(nextAvailableText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
            } else if invoice.deletedAt != nil {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        StatusBadge(
                            title: StaticContent.InvoiceList.invoiceArchived,
                            color: .orange
                        )

                        Text("\(invoice.archiveCategory.displayName)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                    }
                    if let note = invoice.archiveNote, !note.isEmpty {
                        Text("\(note)")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                            .lineLimit(12)
                    }
                }

            } else {
                StatusBadge(
                    title: StaticContent.InvoiceList.invoiceMarkedComplete,
                    color: .green
                )
                Text("\(invoice.paidAtDisplay)")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }

        }
    }

    private var urgencyColor: Color {
        switch state.urgency {
        case .none: return .secondary
        case .low: return .yellow
        case .medium: return .orange
        case .high: return .red
        }
    }
}

