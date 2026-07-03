//
//  UrgencyModifers.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.



import Foundation

func boostUrgency(
    base: RecoveryState.UrgencyLevel,
    invoice: Invoice
) -> RecoveryState.UrgencyLevel {

    if invoice.isBrokenPromiseAfterResolvedDispute {
        return .high
    }

    guard invoice.hasBrokenPromise,
          invoice.promisedPaymentDate != nil
    else {
        return base
    }

    switch base {
    case .low:
        return .medium
    case .medium, .high:
        return .high
    case .none:
        return .none
    }
}

func applyUrgency(
    _ t: EmailTemplate,
    urgency: RecoveryState.UrgencyLevel,
    daysOverdue: Int,
    stage: EscalationStage,
    clientType: Invoice.ClientType
) -> EmailTemplate {

    var template = t
    guard stage == .friendlyReminder || stage == .firmReminder else {
        return template
    }
    if hasClientSpecificCTA(template.cta, clientType: clientType, stage: stage)
    {
        return template
    }

    switch urgency {

    case .low:
        template.cta =
            "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please let me know when I should expect payment."

    case .medium:
        template.cta =
        "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm the expected payment timeline."

    case .high:
        template.cta =
        "Please confirm the current payment status. If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment will be completed."

    case .none:
        break
    }

    return template
}

private func hasClientSpecificCTA(
    _ cta: String,
    clientType: Invoice.ClientType,
    stage: EscalationStage
) -> Bool {

    switch clientType {

    case .paysOnTime:
        return stage == .friendlyReminder || stage == .firmReminder

    case .paysLate:
        return stage == .friendlyReminder || stage == .firmReminder

    case .hardToReach:
        return stage == .friendlyReminder || stage == .firmReminder

    case .newClient:
        return stage == .firmReminder
    }
}
