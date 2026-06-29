//
//  SubjectVariants.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//
import Foundation

func pickSubject(candidates: [String], invoiceId: String) -> String {
    guard !candidates.isEmpty else {
        return "Invoice update"
    }

    let hash = invoiceId.unicodeScalars.reduce(0) { result, scalar in
        result &+ Int(scalar.value)
    }

    let index = abs(hash) % candidates.count
    return candidates[index]
}

func subjectVariants(
    stage: EscalationStage,
    urgency: RecoveryState.UrgencyLevel,
    daysOverdue: Int,
    invoice: Invoice
) -> [String] {
    // Broken promise — highest priority
    if invoice.hasBrokenPromise,
       let promisedDate = invoice.promisedPaymentDate,
       promisedDate <= Date()
    {
        return [
            "Following up on agreed payment date",
            "Checking in — payment date has passed",
            "Update on promised payment",
        ]
    }

    // Dispute re-entry
    if invoice.disputeConsumedAtStageRaw == stage.rawValue {
        return [
            "Following up after our discussion",
            "Picking this up again",
            "Next steps on this invoice",
        ]
    }

    // Hard-to-reach
    if invoice.clientType == .hardToReach,
       stage.rawValue >= EscalationStage.firmReminder.rawValue
    {
        return [
            "Following up — haven’t heard back",
            "Trying to reach you on this",
            "Update needed on this invoice",
        ]
    }

    switch stage {
    case .friendlyReminder:
        if urgency == .low {
            return [
                "Quick follow-up on invoice #\(invoice.invoiceNumber)",
                "Checking in on invoice #\(invoice.invoiceNumber)",
            ]
        }

        if urgency == .medium {
            return [
                "Following up on overdue invoice #\(invoice.invoiceNumber)",
                "Following up regarding invoice #\(invoice.invoiceNumber)",
            ]
        }

        return [
            "Following up on outstanding invoice #\(invoice.invoiceNumber)",
            "Invoice #\(invoice.invoiceNumber) is still pending",
        ]

    case .firmReminder:
        return [
            "Following up on overdue invoice #\(invoice.invoiceNumber)",
            "Invoice #\(invoice.invoiceNumber) is still pending",
            "Checking back on outstanding invoice #\(invoice.invoiceNumber)",
        ]

    case .finalNotice:
        return [
            "Overdue invoice #\(invoice.invoiceNumber) — update needed",
            "Invoice #\(invoice.invoiceNumber) needs attention",
            "Invoice #\(invoice.invoiceNumber) is still pending",
        ]

    case .formalDemandLetter:
        return [
            "Outstanding invoice — next steps",
            "Invoice overdue \(daysOverdue) days",
            "Action required on invoice",
        ]

    default:
        return ["Invoice update"]
    }
}
