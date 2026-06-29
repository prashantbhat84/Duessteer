//
//  DisputeModifiers.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//

//func applyDisputeReentry(
//    _ t: EmailTemplate,
//    invoice: Invoice
//) -> EmailTemplate {
//
//    guard invoice.disputeConsumedAtStageRaw ==
//            invoice.escalationStage.rawValue
//    else {
//        return t
//    }
//
//    var template = t
//
//    template.body = """
//    Thanks for working through the earlier issue.
//
//    \(template.body)
//    """
//
//    return template
//}
func applyDisputeReentry(
    _ t: EmailTemplate,
    invoice: Invoice,
    stage: EscalationStage
) -> EmailTemplate {

    guard invoice.disputeConsumedAtStageRaw == stage.rawValue else {
        return t
    }

    var template = t

    template.body = """
    Thanks for working through the earlier issue.

    \(template.body)
    """

    return template
}
