//
//  EscalationEvent.swift
//  PayChaser
//
//  Created by Prashant Bhat on 19/03/26.
//

import Foundation
import SwiftData


enum EscalationEventType: String, Codable {
    case escalation
    case paid
    case archived
    case created
    case edited
    case paused
    case resumed
    case promiseMade
    case disputeRaised
    case disputeResolved
    case paymentPromiseMissed

}

enum EscalationEventReason: String, Codable {
    case dispute
    case clientRequestedExtension
    case manual
    case clientRefused
}

@Model
final class EscalationEvent {
    var id: UUID

    /// NEW
    var typeRaw: String

    /// EXISTING (keep it optional now)
    var stageRaw: Int?
    var reasonRaw: String?

    var sentAt: Date
    var messagePreview: String?
    var status: String

    @Relationship(inverse: \Invoice.escalationEvents)
    var invoice: Invoice?

    // MARK: - Computed

    var type: EscalationEventType {
        EscalationEventType(rawValue: typeRaw) ?? .escalation
    }

    var reason: EscalationEventReason? {
        guard let reasonRaw else { return nil }
        return EscalationEventReason(rawValue: reasonRaw)
    }

    var stage: EscalationStage? {
        guard let stageRaw else { return nil }
        return EscalationStage(rawValue: stageRaw)
    }

    // MARK: - Init

    init(
        type: EscalationEventType,
        reason: EscalationEventReason? = nil,
        stage: EscalationStage? = nil,
        sentAt: Date = Date(),
        messagePreview: String? = nil,
        status: String = StaticContent.EscalationEvent.sent,
        invoice: Invoice? = nil
    ) {
        id = UUID()
        typeRaw = type.rawValue
        reasonRaw = reason?.rawValue
        stageRaw = stage?.rawValue
        self.sentAt = sentAt
        self.messagePreview = messagePreview
        self.status = status
        self.invoice = invoice
    }
}

extension EscalationEvent {
    var displayTitle: String {
        if let preview = messagePreview,
           !preview.isEmpty
        {
            return preview
        }

        switch type {
        case .escalation:
            return stage?.displayName ?? StaticContent.EscalationEvent.escalation

        case .paid:
            return StaticContent.EscalationEvent.invoiceMarkedAsPaid

        case .archived:
            return StaticContent.EscalationEvent.invoiceArchived

        case .created:
            return StaticContent.EscalationEvent.invoiceCreated

        case .edited:
            return StaticContent.EscalationEvent.invoiceEdited

        case .paused:
            return StaticContent.EscalationEvent.invoiceEscalationPaused

        case .resumed:
            return StaticContent.EscalationEvent.invoiceEscalationResumed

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
