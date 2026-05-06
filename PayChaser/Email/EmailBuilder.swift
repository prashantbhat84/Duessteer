//
//  EmailBuilder.swift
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
print("build email called")
    // 1. Guard: only build when action is required
    guard state.status == .actionRequired else { return nil }
    guard let stage = state.nextRecommendedStage else { return nil }

    // 2. Base template
    let base = getBaseTemplate(stage: stage)

    // 3. Apply modifiers (ordered pipeline)
    let behavior = applyClientBehavior(base, clientType: invoice.clientType, stage: stage)
    let dispute = applyDisputeReentry(behavior, invoice: invoice)
    let promise = applyPromisePressure(dispute, invoice: invoice, stage: stage)

    let effectiveUrgency = boostUrgency(base: state.urgency, invoice: invoice)
    let urgencyApplied = applyUrgency(
        promise,
        urgency: effectiveUrgency,
        daysOverdue: state.daysOverdue
    )

    let finalTemplate = enhanceCTA(urgencyApplied, stage: stage)

    // 4. Subject selection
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

    // 5. Inject subject into template BEFORE rendering
    var templateWithSubject = finalTemplate
    templateWithSubject.subject = subject

    // 6. Render final email (single source of truth)
    return templateWithSubject.render(
        invoice: invoice,
        state: state,
        senderName: senderName
    )
}

