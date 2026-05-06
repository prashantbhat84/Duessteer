//
//  PromiseModifiers.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//
import Foundation
func applyPromisePressure(
    _ t: EmailTemplate,
    invoice: Invoice,
    stage: EscalationStage
) -> EmailTemplate {

    guard invoice.pauseReason == .clientRequestedExtension,
          let date = invoice.pauseUntil,
          Date() > date else {
        return t
    }

    var template = t

    switch stage {

    case .friendlyReminder:
        template.body = """
        Following up as the agreed date (\((date.formatted(date: .long, time: .omitted)))) has passed.

        \(template.body)
        """

    case .firmReminder:
        template.body = """
        As discussed, the payment was expected by \((date.formatted(date: .long, time: .omitted))).

        \(template.body)

        Could you share an update?
        """

    case .finalNotice, .formalDemandLetter:
        template.body = """
        The agreed payment date (\((date.formatted(date: .long, time: .omitted)))) has passed, and this remains unpaid.

        \(template.body)

        This now requires immediate attention.
        """

    default:
        break
    }

    return template
}
