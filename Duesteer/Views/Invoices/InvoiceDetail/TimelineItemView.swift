//
//  TimelineItemView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 19/03/26.
//
import SwiftUI

struct TimelineItemView: View {
    let event: EscalationEvent
    let isLatest: Bool
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // MARK: - Dot

            Circle()
                .fill(isLatest ? Color.black : Color.gray.opacity(0.4))
                .frame(width: 8, height: 8)
                .padding(.top, 6)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    //                    Text(title(for: event))
                    Text(event.displayTitle)
                        .font(.headline)

                    Spacer()

                    if event.type == .escalation {
                        Text(statusText(for: event))
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }

                Text(
                    event.sentAt.formatted(date: .abbreviated, time: .shortened)
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
    }

    /// 👇 KEEP IT HERE
    private func title(for event: EscalationEvent) -> String {
        if let preview = event.messagePreview,
            !preview.isEmpty
        {
            return preview
        }
        switch event.type {
        case .escalation:
            return event.stage?.displayName ?? ""
        case .paid:
            return StaticContent.EscalationEvent.invoiceMarkedAsPaid
        case .archived:
            return StaticContent.InvoiceList.invoiceArchived
        case .created:
            return StaticContent.EscalationEvent.invoiceCreated
        case .edited:
            return StaticContent.EscalationEvent.invoiceEdited
        case .paused:
            return StaticContent.InvoiceDetail.pausedBannerTitle
        case .resumed:
            return StaticContent.EscalationEvent.invoiceEscalationResumed
        case .promiseMade:
            return StaticContent.EscalationEvent.promiseToPayMade
        case .disputeRaised:
            return StaticContent.EscalationEvent.disputeRaised
        case .disputeResolved:
            return StaticContent.EscalationEvent.disputeResolved
        case .paymentPromiseMissed:
            return StaticContent.EscalationEvent.promiseToPayBroken
        }
    }

    func statusText(for event: EscalationEvent) -> String {
        switch event.type {
        case .escalation:
            return StaticContent.EscalationEvent.sent
        case .paid:
            return StaticContent.EscalationEvent.completed
        case .archived:
            return StaticContent.RowView.archived
        case .created:
            return StaticContent.EscalationEvent.created
        case .edited:
            return StaticContent.EscalationEvent.edited
        case .paused:
            return StaticContent.EscalationEvent.paused
        case .resumed:
            return StaticContent.EscalationEvent.resumed
        case .promiseMade:
            return StaticContent.EscalationEvent.promiseToPay
        case .disputeRaised:
            return StaticContent.EscalationEvent.disputeRaised
        case .disputeResolved:
            return StaticContent.EscalationEvent.disputeResolved
        case .paymentPromiseMissed:
            return StaticContent.EscalationEvent.promiseToPayBroken
        }
    }
}
