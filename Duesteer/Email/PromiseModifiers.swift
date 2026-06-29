//
//  PromiseModifiers.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//
//import Foundation
//func applyPromisePressure(
//    _ t: EmailTemplate,
//    invoice: Invoice,
//    stage: EscalationStage
//) -> EmailTemplate {
//
//    guard invoice.hasBrokenPromise,
//          let date = invoice.promisedPaymentDate
//    else {
//        return t
//    }
//
//    var template = t
//
//    switch stage {
//
//    case .friendlyReminder:
//        template.body = """
//        Following up as the agreed date (\((date.formatted(date: .long, time: .omitted)))) has passed.
//
//        \(template.body)
//        """
//
//    case .firmReminder:
//        template.body = """
//        As discussed, the payment was expected by \((date.formatted(date: .long, time: .omitted))).
//
//        \(template.body)
//
//        I still haven't received payment or an updated timeline.
//        """
//
//    case .finalNotice, .formalDemandLetter:
//        template.body = """
//        The agreed payment date (\((date.formatted(date: .long, time: .omitted)))) has passed, and this remains unpaid.
//
//        \(template.body)
//
//        I need a clear update on how this will now be resolved.
//        """
//
//    default:
//        break
//    }
//
//    return template
//}

import Foundation

func applyPromisePressure(
    _ t: EmailTemplate,
    invoice: Invoice,
    stage: EscalationStage
) -> EmailTemplate {

    guard invoice.hasBrokenPromise,
          let date = invoice.promisedPaymentDate,
          date <= Date()
    else {
        return t
    }

    var template = t

    switch stage {

    case .friendlyReminder:
        template.body = """
        Following up as the agreed date (\(date.formatted(date: .long, time: .omitted))) has passed.

        \(template.body)
        """

    case .firmReminder:
        template.body = """
        As discussed, the payment was expected by \(date.formatted(date: .long, time: .omitted)).

        \(template.body)

        I still haven't received payment or an updated timeline.
        """

    case .finalNotice, .formalDemandLetter:
        template.body = """
        The agreed payment date (\(date.formatted(date: .long, time: .omitted))) has passed, and this remains unpaid.

        \(template.body)

        I need a clear update on how this will now be resolved.
        """

    default:
        break
    }

    return template
}
