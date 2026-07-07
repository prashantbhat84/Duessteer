//
//  PromiseModifiers.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//

import Foundation

func promiseTemplateIfNeeded(
    invoice: Invoice,
    stage: EscalationStage
) -> EmailTemplate? {

    guard invoice.hasBrokenPromise,
        let promisedDate = invoice.promisedPaymentDate
    else {
        return nil
    }

    let promisedDateText = promisedDate.formatted(
        date: .long,
        time: .omitted
    )

    let followedResolvedDispute =
        invoice.isBrokenPromiseAfterResolvedDispute

    return EmailTemplate(
        subject: "",
        opener: "Hi {clientName},",
        body: brokenPromiseBody(
            stage: stage,
            clientType: invoice.clientType,
            promisedDateText: promisedDateText,
            followedResolvedDispute: followedResolvedDispute
        ),
        cta: brokenPromiseCTA(
            stage: stage,
            clientType: invoice.clientType,
            followedResolvedDispute: followedResolvedDispute
        )
    )
}

// MARK: - Complete Broken-Promise Body

private func brokenPromiseBody(
    stage: EscalationStage,
    clientType: Invoice.ClientType,
    promisedDateText: String,
    followedResolvedDispute: Bool
) -> String {

    let context: String

    if followedResolvedDispute {
        context = brokenPromiseAfterDisputeContext(
            clientType: clientType,
            promisedDateText: promisedDateText
        )
    } else {
        context = ordinaryBrokenPromiseContext(
            clientType: clientType,
            promisedDateText: promisedDateText
        )
    }

    let invoiceDetails = """
        Invoice #{invoiceId} for {amount} is now {daysOverdue} days overdue and remains unpaid.
        """

    switch stage {

    case .friendlyReminder:
        return """
            \(context)

            \(invoiceDetails)
            """

    case .firmReminder:
        return """
            \(context)

            \(invoiceDetails)
            """

    case .finalNotice:
        return """
            \(context)

            \(invoiceDetails)

            This is the final reminder before the matter moves to a formal demand for payment.
            """

    case .formalDemandLetter:
        let additionalContext: String

        if followedResolvedDispute {
            additionalContext = """
                The previously raised issue has been resolved, and there is no unresolved dispute preventing payment. The agreed payment commitment has not been honoured.
                """
        } else {
            additionalContext = """
                The agreed payment commitment has not been honoured.
                """
        }

        return """
            \(context)

            \(invoiceDetails)

            \(additionalContext)

            This email serves as a formal demand for payment.

            Payment deadline: {paymentDeadline}

            Payment in full is now required within {deadlineDays} calendar days of this notice, no later than {paymentDeadline}.
            """

    default:
        return """
            \(context)

            \(invoiceDetails)
            """
    }
}

// MARK: - Context

private func ordinaryBrokenPromiseContext(
    clientType: Invoice.ClientType,
    promisedDateText: String
) -> String {

    switch clientType {

    case .newClient:
        return """
            Payment was expected by \(promisedDateText), but the agreed date has now passed.
            """

    case .paysOnTime:
        return """
            Payment was expected by \(promisedDateText). That date has now passed, which is unusual based on our previous payment history.
            """

    case .paysLate:
        return """
            Payment was expected by \(promisedDateText), but the agreed date has passed despite the additional time provided.
            """

    case .hardToReach:
        return """
            Payment was expected by \(promisedDateText), but the agreed date has passed and I have not received a clear update.
            """
    }
}

private func brokenPromiseAfterDisputeContext(
    clientType: Invoice.ClientType,
    promisedDateText: String
) -> String {

    switch clientType {

    case .newClient:
        return """
            After the earlier issue was resolved, payment was agreed for \(promisedDateText). That date has now passed.
            """

    case .paysOnTime:
        return """
            After the earlier issue was resolved, payment was agreed for \(promisedDateText). That date has now passed, which is unusual based on our previous payment history.
            """

    case .paysLate:
        return """
            After the earlier issue was resolved, payment was agreed for \(promisedDateText). Despite the additional time provided, that date has now passed.
            """

    case .hardToReach:
        return """
            After the earlier issue was resolved, payment was agreed for \(promisedDateText). That date has passed, and I still have not received payment or a clear update.
            """
    }
}

// MARK: - CTA

private func brokenPromiseCTA(
    stage: EscalationStage,
    clientType: Invoice.ClientType,
    followedResolvedDispute: Bool
) -> String {

    if stage == .formalDemandLetter {
        return """
            Once payment has been made, please reply with the payment reference or expected credit date.

            If payment is not received by this deadline, I may proceed with the next appropriate external recovery action without further reminder.
            """
    }

    let revisedDateText: String

    if followedResolvedDispute {
        revisedDateText = "a firm revised payment date"
    } else {
        switch clientType {
        case .newClient, .paysOnTime:
            revisedDateText = "a revised payment date"

        case .paysLate, .hardToReach:
            revisedDateText = "a firm revised payment date"
        }
    }

    let request: String

    switch clientType {
    case .hardToReach:
        request = """
            Please reply with the current payment status and \(revisedDateText). If payment is already in process, please share the payment reference and expected credit date.
            """

    default:
        request = """
            Please confirm \(revisedDateText). If payment is already in process, please share the payment reference and expected credit date.
            """
    }

    return request
}
