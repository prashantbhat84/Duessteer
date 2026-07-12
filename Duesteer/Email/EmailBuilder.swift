//
//  EmailBuilder.swift
//  DueSteer
//

import Foundation

func buildEmail(
    state: RecoveryState,
    invoice: Invoice,
    senderName: String
) -> EmailContent? {
    guard state.status == .actionRequired else {
        return nil
    }

    guard let stage = state.nextRecommendedStage else {
        return nil
    }

    let finalTemplate: EmailTemplate

    // Promise templates return nil for Friendly Reminder.
    // Therefore Friendly Reminder always enters the tested normal flow.
    if let promiseTemplate = promiseTemplateIfNeeded(
        invoice: invoice,
        stage: stage
    ) {
        finalTemplate = promiseTemplate

    } else {
        // Existing normal flow — unchanged.
        let base = getBaseTemplate(
            stage: stage,
            urgency: state.urgency,
            clientType: invoice.clientType
        )

        switch stage {
        case .friendlyReminder, .firmReminder:
            let behavior = applyClientBehavior(
                base,
                clientType: invoice.clientType,
                stage: stage,
                urgency: state.urgency
            )

            finalTemplate = applyUrgency(
                behavior,
                urgency: state.urgency,
                daysOverdue: state.daysOverdue,
                stage: stage,
                clientType: invoice.clientType
            )

        default:
            // Existing Final Notice and Formal Demand normal templates.
            finalTemplate = base
        }
    }

    let subjectList = subjectVariants(
        stage: stage,
        urgency: state.urgency,
        daysOverdue: state.daysOverdue,
        invoice: invoice
    )

    let subject = pickSubject(
        candidates: subjectList,
        invoiceId: invoice.id.uuidString
    )

    var templateWithSubject = finalTemplate
    templateWithSubject.subject = subject

    return templateWithSubject.render(
        invoice: invoice,
        state: state,
        senderName: senderName
    )
}
