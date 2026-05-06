//
//  DisputeModifiers.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//

func applyDisputeReentry(
    _ t: EmailTemplate,
    invoice: Invoice
) -> EmailTemplate {

    guard invoice.disputeJustResolved else { return t }

    var template = t

    template.body = """
    Following up after resolving our earlier discussion.

    \(template.body)
    """

    return template
}
