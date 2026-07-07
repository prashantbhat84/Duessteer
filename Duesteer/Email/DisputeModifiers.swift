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
    _ template: EmailTemplate,
    invoice: Invoice,
    stage: EscalationStage
) -> EmailTemplate {

    guard !invoice.hasBrokenPromise,
          invoice.hasResolvedDisputeAtCurrentStage
    else {
        return template
    }

    var result = template

    if stage == .formalDemandLetter {
        result.body = """
        The issue previously raised regarding this invoice has been resolved. There is no outstanding dispute preventing payment.

        \(result.body)
        """
    } else {
        result.body = """
        Thanks for working through the earlier issue.

        \(result.body)
        """
    }

    return result
}
