//
//  SubjectVariants.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//
import Foundation
func pickSubject(candidates: [String], invoiceId: String) -> String {
    let index = abs(invoiceId.hashValue) % candidates.count
    return candidates[index]
}

func subjectVariants(
    stage: EscalationStage,
    urgency: RecoveryState.UrgencyLevel,
    daysOverdue: Int,
    invoice: Invoice
) -> [String] {

    // 🔥 Broken promise (highest priority)
    if invoice.pauseReason == .clientRequestedExtension,
       let date = invoice.pauseUntil,
       Date() > date {

        return [
            "Following up on agreed payment date",
            "Checking in — payment date has passed",
            "Update on payment promised"
        ]
    }

    // 🔥 Dispute re-entry (only once) // n
    if invoice.disputeJustResolved {
        return [
            "Following up after our discussion",
            "Picking this up again",
            "Next steps on this invoice"
        ]
    }

    // 🔥 Hard-to-reach
    if invoice.clientType == .hardToReach &&
        stage.rawValue >= EscalationStage.firmReminder.rawValue {

        return [
            "Following up — haven’t heard back",
            "Trying to reach you on this",
            "Quick response needed on invoice"
        ]
    }

    // Default
    switch stage {

    case .friendlyReminder:
        return [
            "Quick check on  invoice #\(invoice.invoiceNumber)",
            "Just checking in on payment",
            "Invoice — quick follow-up"
        ]

    case .firmReminder:
        return [
            "Invoice is now overdue",
            "Following up on pending invoice",
            "Payment still pending — quick check"
        ]

    case .finalNotice:
        return [
            "Invoice still pending",
            "This invoice needs attention",
            "Overdue invoice — update needed"
        ]

    case .formalDemandLetter:
        return [
            "Outstanding invoice — next steps",
            "Invoice overdue \(daysOverdue) days",
            "Action required on invoice"
        ]

    default:
        return ["Invoice update"]
    }
}
