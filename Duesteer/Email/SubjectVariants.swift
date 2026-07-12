//
//  SubjectVariants.swift
//  DueSteer
//

import Foundation

func pickSubject(
    candidates: [String],
    invoiceId: String
) -> String {
    guard !candidates.isEmpty else {
        return "Invoice update"
    }

    let hash = invoiceId.unicodeScalars.reduce(0) {
        result,
        scalar in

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
    // PromiseEmailContext only exists for Firm, Final and Formal.
    // Friendly Reminder therefore falls through to normal subjects.
    if let context = PromiseEmailContext(
        invoice: invoice,
        stage: stage
    ) {
        return promiseSubjectVariants(
            stage: stage,
            invoice: invoice,
            context: context
        )
    }

    // Existing normal flow below — unchanged.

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

// MARK: - Promise Subjects

private func promiseSubjectVariants(
    stage: EscalationStage,
    invoice: Invoice,
    context: PromiseEmailContext
) -> [String] {
    switch context.scenario {
    case .ordinary:
        return ordinaryPromiseSubjectVariants(
            stage: stage,
            invoice: invoice,
            frequency: context.frequency
        )

    case .afterResolvedDispute:
        return postDisputePromiseSubjectVariants(
            stage: stage,
            invoice: invoice,
            repeated: context.hasRepeatedBehaviour
        )
    }
}

// MARK: Ordinary Broken Promise Subjects

private func ordinaryPromiseSubjectVariants(
    stage: EscalationStage,
    invoice: Invoice,
    frequency: PromiseEmailFrequency
) -> [String] {
    switch frequency {
    case .first:
        switch stage {
        case .firmReminder:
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
                "Formal demand following missed payment date — invoice #\(invoice.invoiceNumber)",
                "Formal demand for payment — invoice #\(invoice.invoiceNumber)",
                "Invoice #\(invoice.invoiceNumber) — formal payment request"
            ]

        default:
            return [
                "Payment update required — invoice #\(invoice.invoiceNumber)"
            ]
        }

    case .repeated:
        switch stage {
        case .firmReminder:
            return [
                "Multiple payment commitments missed — invoice #\(invoice.invoiceNumber)",
                "Payment required after missed commitments — invoice #\(invoice.invoiceNumber)",
                "Agreed payment dates have passed — invoice #\(invoice.invoiceNumber)"
            ]

        case .finalNotice:
            return [
                "Final notice after missed payment commitments — invoice #\(invoice.invoiceNumber)",
                "Final payment reminder — invoice #\(invoice.invoiceNumber)",
                "Action required after missed commitments — invoice #\(invoice.invoiceNumber)"
            ]

        case .formalDemandLetter:
            return [
                "Formal demand after missed payment commitments — invoice #\(invoice.invoiceNumber)",
                "Formal demand for payment — invoice #\(invoice.invoiceNumber)",
                "Invoice #\(invoice.invoiceNumber) — formal payment demand"
            ]

        default:
            return [
                "Payment required after missed commitments — invoice #\(invoice.invoiceNumber)"
            ]
        }
    }
}

// MARK: Broken Promise After Dispute Subjects

private func postDisputePromiseSubjectVariants(
    stage: EscalationStage,
    invoice: Invoice,
    repeated: Bool
) -> [String] {
    if repeated {
        switch stage {
        case .firmReminder:
            return [
                "Payment required after resolved issues — invoice #\(invoice.invoiceNumber)",
                "Multiple payment commitments missed — invoice #\(invoice.invoiceNumber)",
                "Urgent payment update required — invoice #\(invoice.invoiceNumber)"
            ]

        case .finalNotice:
            return [
                "Final notice after missed payment commitments — invoice #\(invoice.invoiceNumber)",
                "Final payment reminder — invoice #\(invoice.invoiceNumber)",
                "Action required — invoice #\(invoice.invoiceNumber)"
            ]

        case .formalDemandLetter:
            return [
                "Formal demand after missed payment commitments — invoice #\(invoice.invoiceNumber)",
                "Formal demand for payment — invoice #\(invoice.invoiceNumber)",
                "Invoice #\(invoice.invoiceNumber) — formal payment demand"
            ]

        default:
            return [
                "Payment required — invoice #\(invoice.invoiceNumber)"
            ]
        }
    }

    switch stage {
    case .firmReminder:
        return [
            "Payment commitment not met — invoice #\(invoice.invoiceNumber)",
            "Payment required after resolved issue — invoice #\(invoice.invoiceNumber)",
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
