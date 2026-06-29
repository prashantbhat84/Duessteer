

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

    let base = getBaseTemplate(
        stage: stage,
        urgency: effectiveUrgency
    )

    let behavior = applyClientBehavior(
        base,
        clientType: invoice.clientType,
        stage: stage,
        urgency: effectiveUrgency
    )

    let dispute = applyDisputeReentry(
        behavior,
        invoice: invoice,
        stage: stage
    )

    let promise = applyPromisePressure(
        dispute,
        invoice: invoice,
        stage: stage
    )

    let urgencyApplied = applyUrgency(
        promise,
        urgency: effectiveUrgency,
        daysOverdue: state.daysOverdue,
        stage: stage,
        clientType: invoice.clientType
    )

    let finalTemplate = enhanceCTA(
        urgencyApplied,
        stage: stage
    )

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
