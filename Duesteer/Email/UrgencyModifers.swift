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

    guard invoice.hasBrokenPromise,
          let date = invoice.promisedPaymentDate
    else {
        return base
    }

    switch base {
    case .low:
        return .medium

    case .medium:
        return .high

    case .high:
        return .high

    case .none:
        return .none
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
        template.cta =
        "Let me know when I should expect payment."

    case .medium:
        template.cta =
        "Could you confirm the expected payment timeline?"

    case .high:
        template.cta =
        "I’d appreciate an update on the payment timeline."
    case .none:
        break
    }

    return template
}
