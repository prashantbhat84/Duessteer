//
//  PromiseModifiers.swift
//  DueSteer
//

import Foundation

func promiseTemplateIfNeeded(
    invoice: Invoice,
    stage: EscalationStage
) -> EmailTemplate? {
    guard let context = PromiseEmailContext(
        invoice: invoice,
        stage: stage
    ) else {
        return nil
    }

    let promisedDateText = context.promisedDate.formatted(
        date: .long,
        time: .omitted
    )

    return EmailTemplate(
        subject: "",
        opener: "Hi {clientName},",
        body: brokenPromiseBody(
            stage: stage,
            clientType: invoice.clientType,
            promisedDateText: promisedDateText,
            context: context
        ),
        cta: brokenPromiseCTA(
            stage: stage,
            clientType: invoice.clientType,
            context: context
        )
    )
}

// MARK: - Body

private func brokenPromiseBody(
    stage: EscalationStage,
    clientType: Invoice.ClientType,
    promisedDateText: String,
    context: PromiseEmailContext
) -> String {
    let behaviourContext = brokenPromiseContext(
        clientType: clientType,
        promisedDateText: promisedDateText,
        context: context
    )

    let invoiceDetails = """
    Invoice #{invoiceId} for {amount} remains unpaid and is now {daysOverdue} days overdue.
    """

    switch stage {
    case .firmReminder:
        return """
        \(behaviourContext)

        \(invoiceDetails)

        I now need a clear update on the current payment status.
        """

    case .finalNotice:
        let noOutstandingDispute: String

        if context.scenario == .afterResolvedDispute {
            noOutstandingDispute = """

            There is no outstanding dispute preventing payment.
            """
        } else {
            noOutstandingDispute = ""
        }

        return """
        \(behaviourContext)

        \(invoiceDetails)\(noOutstandingDispute)

        This is the final reminder before the matter moves to a formal demand for payment.
        """

    case .formalDemandLetter:
        let noOutstandingDispute: String

        if context.scenario == .afterResolvedDispute {
            noOutstandingDispute = """

            There is no outstanding dispute preventing payment.
            """
        } else {
            noOutstandingDispute = ""
        }

        return """
        \(behaviourContext)

        \(invoiceDetails)\(noOutstandingDispute)

        This email serves as a formal demand for payment.

        Payment deadline: {paymentDeadline}

        Payment in full is required within {deadlineDays} calendar days of this notice, no later than {paymentDeadline}.
        """

    default:
        // Friendly Reminder never reaches this point.
        return ""
    }
}

// MARK: - Behaviour Context

private func brokenPromiseContext(
    clientType: Invoice.ClientType,
    promisedDateText: String,
    context: PromiseEmailContext
) -> String {
    switch context.scenario {
    case .ordinary:
        return ordinaryBrokenPromiseContext(
            clientType: clientType,
            promisedDateText: promisedDateText,
            frequency: context.frequency
        )

    case .afterResolvedDispute:
        return brokenPromiseAfterDisputeContext(
            clientType: clientType,
            promisedDateText: promisedDateText,
            repeated: context.hasRepeatedBehaviour
        )
    }
}

// MARK: Ordinary Broken Promise

private func ordinaryBrokenPromiseContext(
    clientType: Invoice.ClientType,
    promisedDateText: String,
    frequency: PromiseEmailFrequency
) -> String {
    switch frequency {
    case .first:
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

    case .repeated:
        switch clientType {
        case .newClient:
            return """
            Payment was most recently expected by \(promisedDateText), but that agreed date has also passed. Multiple agreed payment dates have now passed without payment.
            """

        case .paysOnTime:
            return """
            Payment was most recently expected by \(promisedDateText), but that agreed date has also passed. Multiple payment commitments have now been missed, which is unusual based on our previous payment history.
            """

        case .paysLate:
            return """
            Despite the additional time provided, payment was most recently expected by \(promisedDateText), and that agreed date has also passed. Multiple payment commitments have now been missed.
            """

        case .hardToReach:
            return """
            Payment was most recently expected by \(promisedDateText), but that agreed date has also passed. Multiple payment commitments have now been missed, and I still have not received payment or a clear update.
            """
        }
    }
}

// MARK: Broken Promise After Resolved Dispute

private func brokenPromiseAfterDisputeContext(
    clientType: Invoice.ClientType,
    promisedDateText: String,
    repeated: Bool
) -> String {
    if repeated {
        switch clientType {
        case .newClient:
            return """
            The issues previously raised regarding this invoice were resolved, but the latest agreed payment date of \(promisedDateText) has also passed. Multiple payment commitments have now been missed.
            """

        case .paysOnTime:
            return """
            The issues previously raised regarding this invoice were resolved, but the latest agreed payment date of \(promisedDateText) has also passed. Multiple payment commitments have now been missed, which is unusual based on our previous payment history.
            """

        case .paysLate:
            return """
            The issues previously raised regarding this invoice were resolved, but the latest agreed payment date of \(promisedDateText) has also passed despite the additional time provided. Multiple payment commitments have now been missed.
            """

        case .hardToReach:
            return """
            The issues previously raised regarding this invoice were resolved, but the latest agreed payment date of \(promisedDateText) has also passed. Multiple payment commitments have now been missed, and I still have not received payment or a clear update.
            """
        }
    }

    switch clientType {
    case .newClient:
        return """
        After the earlier issue was resolved, payment was agreed for \(promisedDateText). That date has now passed, and the invoice remains unpaid.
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
    context: PromiseEmailContext
) -> String {
    switch stage {
    case .firmReminder:
        return firmBrokenPromiseCTA(
            clientType: clientType,
            context: context
        )

    case .finalNotice:
        return """
        Please arrange payment now and confirm once completed. If payment is already in process, please share the payment reference and expected credit date.
        """

    case .formalDemandLetter:
        return """
        Once payment has been made, please reply with the payment reference or expected credit date.

        If payment is not received by this deadline, I may proceed with the next appropriate external recovery action without further reminder.
        """

    default:
        return ""
    }
}

private func firmBrokenPromiseCTA(
    clientType: Invoice.ClientType,
    context: PromiseEmailContext
) -> String {
    let requiresPaymentNow =
        context.scenario == .afterResolvedDispute ||
        context.frequency == .repeated

    if requiresPaymentNow {
        return """
        Please arrange payment now and confirm once completed. If payment is already in process, please share the payment reference and expected credit date.
        """
    }

    // Only the first ordinary broken promise at Firm Reminder
    // allows one revised commitment.
    if clientType == .hardToReach {
        return """
        Please reply with the current payment status. If payment is already in process, please share the payment reference and expected credit date. Otherwise, please provide a firm revised payment date.
        """
    }

    return """
    Please confirm a firm revised payment date. If payment is already in process, please share the payment reference and expected credit date.
    """
}
