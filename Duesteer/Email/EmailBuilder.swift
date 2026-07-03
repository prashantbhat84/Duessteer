

//
//  EmailBuilder.swift (UPDATED)
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//
import Foundation

func buildEmail(
    state: RecoveryState,
    invoice: Invoice,
    senderName: String
) -> EmailContent? {
    guard state.status == .actionRequired else { return nil }
    guard let stage = state.nextRecommendedStage else { return nil }

    let effectiveUrgency = boostUrgency(
        base: state.urgency,
        invoice: invoice
    )

    let finalTemplate: EmailTemplate

    if let promiseTemplate = promiseTemplateIfNeeded(
        invoice: invoice,
        stage: stage
    ) {
        // Broken promise templates are complete templates.
        // Do not stack normal, dispute, tone, or urgency copy on them.
        finalTemplate = promiseTemplate

    } else {
        let base = getBaseTemplate(
            stage: stage,
            urgency: state.urgency,
            clientType: invoice.clientType
        )

        let normalTemplate: EmailTemplate

        switch stage {

        case .friendlyReminder, .firmReminder:
            let behavior = applyClientBehavior(
                base,
                clientType: invoice.clientType,
                stage: stage,
                urgency: effectiveUrgency
            )

            normalTemplate = applyUrgency(
                behavior,
                urgency: effectiveUrgency,
                daysOverdue: state.daysOverdue,
                stage: stage,
                clientType: invoice.clientType
            )

        default:
            // Final Notice and Formal Demand are already classified
            // by customer type inside BaseTemplates.
            normalTemplate = base
        }

        finalTemplate = applyDisputeReentry(
            normalTemplate,
            invoice: invoice,
            stage: stage
        )
    }

    let subjectList = subjectVariants(
        stage: stage,
        urgency: effectiveUrgency,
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
