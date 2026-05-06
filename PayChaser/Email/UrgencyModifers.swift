//
//  UrgencyModifers.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//
import Foundation
func boostUrgency(
    base: RecoveryState.UrgencyLevel,
    invoice: Invoice
) -> RecoveryState.UrgencyLevel {

    guard invoice.wasPaused,
          let lifted = invoice.pauseLiftedAt else {
        return base
    }

    let days = Calendar.current.dateComponents([.day], from: lifted, to: Date()).day ?? 0
    guard days <= 7 else { return base }

    switch base {
    case .low: return .medium
    case .medium: return .high
    case .high: return .high
    case .none: return .none
    }
}

func applyUrgency(
    _ t: EmailTemplate,
    urgency: RecoveryState.UrgencyLevel,
    daysOverdue: Int
) -> EmailTemplate {

    var template = t

    switch urgency {

    case .low:
        break

    case .medium:
        template.body += "\n\nThis is now overdue."

    case .high:
        template.opener = "Invoice #{invoiceId} is now significantly overdue."

        template.body = """
        This invoice has remained unpaid for a while now.

        \(template.body)
        """

        template.cta = "Please confirm payment or share an update today."

    case .none:
        break
    }

    return template
}
