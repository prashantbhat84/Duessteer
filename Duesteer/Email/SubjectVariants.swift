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
    
    if invoice.isBrokenPromiseAfterResolvedDispute {
        switch stage {
        case .friendlyReminder, .firmReminder:
            return [
                "Payment commitment not met — invoice #\(invoice.invoiceNumber)",
                "Urgent payment update required — invoice #\(invoice.invoiceNumber)",
                "Agreed payment date has passed — invoice #\(invoice.invoiceNumber)"
            ]

        case .finalNotice:
            return [
                "Final follow-up after missed payment commitment — invoice #\(invoice.invoiceNumber)",
                "Final payment reminder — invoice #\(invoice.invoiceNumber)",
                "Action required — invoice #\(invoice.invoiceNumber)"
            ]

        case .formalDemandLetter:
            return [
                "Formal demand following missed payment commitment — invoice #\(invoice.invoiceNumber)",
                "Formal demand for payment — invoice #\(invoice.invoiceNumber)",
                "Invoice #\(invoice.invoiceNumber) — formal payment request"
            ]

        default:
            return [
                "Payment commitment not met — invoice #\(invoice.invoiceNumber)"
            ]
        }
    }
    // Broken promise — highest priority
    if invoice.hasBrokenPromise,
       invoice.promisedPaymentDate != nil
    {
        switch stage {

        case .friendlyReminder, .firmReminder:
            return [
                "Agreed payment date has passed — invoice #\(invoice.invoiceNumber)",
                "Following up on promised payment — invoice #\(invoice.invoiceNumber)",
                "Payment update required — invoice #\(invoice.invoiceNumber)"
            ]

        case .finalNotice:
            return [
                "Final follow-up after agreed payment date — invoice #\(invoice.invoiceNumber)",
                "Final payment reminder — invoice #\(invoice.invoiceNumber)",
                "Action required after missed payment date — invoice #\(invoice.invoiceNumber)"
            ]

        case .formalDemandLetter:
            return [
                "Formal demand for payment — invoice #\(invoice.invoiceNumber)",
                "Formal demand following missed payment date — invoice #\(invoice.invoiceNumber)",
                "Invoice #\(invoice.invoiceNumber) — formal payment request"
            ]

        default:
            return [
                "Following up on promised payment — invoice #\(invoice.invoiceNumber)"
            ]
        }
    }

    // Dispute re-entry
    if !invoice.hasBrokenPromise,
       invoice.hasResolvedDisputeAtCurrentStage
    {
        return [
            "Following up after our discussion — invoice #\(invoice.invoiceNumber)",
            "Next steps on invoice #\(invoice.invoiceNumber)",
            "Payment update after our discussion — invoice #\(invoice.invoiceNumber)"
        ]
    }

    // Hard-to-reach
    if invoice.clientType == .hardToReach,
       stage == .firmReminder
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
            "Final payment reminder — invoice #\(invoice.invoiceNumber)",
            "Final notice regarding invoice #\(invoice.invoiceNumber)",
            "Action required on overdue invoice #\(invoice.invoiceNumber)"
        ]

    case .formalDemandLetter:
        return [
            "Formal demand for payment — invoice #\(invoice.invoiceNumber)",
            "Payment demand — invoice #\(invoice.invoiceNumber)",
            "Invoice #\(invoice.invoiceNumber) — formal payment request"
        ]

    default:
        return ["Invoice update"]
    }
}
