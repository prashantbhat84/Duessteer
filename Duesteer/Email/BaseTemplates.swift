////
////  BaseTemplates.swift
////  PayChaser
////
////  Created by Prashant Bhat on 05/05/26.
////
//
// func getBaseTemplate(stage: EscalationStage) -> EmailTemplate {
//
//    switch stage {
//
//    case .friendlyReminder:
//        return EmailTemplate(
//            subject: "",
//            opener: "Hi {clientName},",
//            body: """
//            Just checking in regarding invoice #{invoiceId} for {amount}, which is now {daysOverdue} days overdue.
//            """,
//            cta: "Let me know if this is already in process or if you need anything from my side."
//        )
//    case .firmReminder:
//        return EmailTemplate(
//            subject: "",
//            opener: "Following up — invoice #{invoiceId} is now overdue.",
//            body: "I wanted to check where things stand on this.",
//            cta: "Could you share a quick update?"
//        )
//
//    case .finalNotice:
//        return EmailTemplate(
//            subject: "",
//            opener: "This invoice is still pending.",
//            body: "It’s been outstanding for some time and needs attention.",
//            cta: "Please confirm when this will be resolved."
//        )
//
//    case .formalDemandLetter:
//        return EmailTemplate(
//            subject: "",
//            opener: "This invoice remains unpaid.",
//            body: "Despite previous follow-ups, this has not yet been settled.",
//            cta: "Please respond with an update or confirm payment."
//        )
//
//    default:
//        return EmailTemplate(subject: "", opener: "", body: "", cta: "")
//    }
// }
//
//  BaseTemplates.swift (IMPROVED)
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//

// func getBaseTemplate(
//    stage: EscalationStage,
//    urgency: RecoveryState.UrgencyLevel
// ) -> EmailTemplate {
//
//    switch stage {
//
//    case .friendlyReminder:
//        return friendlyReminderBase(urgency: urgency)
//
//    case .firmReminder:
//        return EmailTemplate(
//            subject: "",
//            opener: "Following up — invoice #{invoiceId} is now overdue.",
//            body: "I wanted to check where things stand on this.",
//            cta: "Could you share a quick update?"
//        )
//
//    case .finalNotice:
//        return EmailTemplate(
//            subject: "",
//            opener: "This invoice is still pending.",
//            body: "It's been outstanding for some time and needs attention.",
//            cta: "Please confirm when this will be resolved."
//        )
//
//    case .formalDemandLetter:
//        return EmailTemplate(
//            subject: "",
//            opener: "This invoice remains unpaid.",
//            body: "Despite previous follow-ups, this has not yet been settled.",
//            cta: "Please respond with an update or confirm payment."
//        )
//
//    default:
//        return EmailTemplate(subject: "", opener: "", body: "", cta: "")
//    }
// }
//
//// MARK: - FRIENDLY REMINDER: Urgency-Aware Base
//
// private func friendlyReminderBase(
//    urgency: RecoveryState.UrgencyLevel
// ) -> EmailTemplate {
//
//    switch urgency {
//
//    case .low:  // 1-14 days overdue
//        return EmailTemplate(
//            subject: "",
//            opener: "Hi {clientName},",
//            body: """
//            Just confirming you received invoice #{invoiceId} for {amount}.
//
//            It's now {daysOverdue} days past due. Let me know if you need anything from me.
//            """,
//            cta: "When can I expect payment?"
//        )
//
//    case .medium:  // 15-45 days overdue
//        return EmailTemplate(
//            subject: "",
//            opener: "Hi {clientName},",
//            body: """
//            Following up on invoice #{invoiceId} for {amount}, which was due on {dueDate} and is now {daysOverdue} days overdue.
//
//            I wanted to check if you have everything you need from me and when I should expect payment.
//            """,
//            cta: "Can you confirm the expected payment date?"
//        )
//
//    case .high:  // 46+ days overdue
//        return EmailTemplate(
//            subject: "",
//            opener: "Hi {clientName},",
//            body: """
//            Invoice #{invoiceId} for {amount} is now {daysOverdue} days overdue.
//
//            This is significantly overdue and I need to resolve it.
//            Can you let me know what's happening with payment?
//            """,
//            cta: "Please confirm the payment date or explain what's preventing it."
//        )
//
//    case .none:
//        return EmailTemplate(subject: "", opener: "", body: "", cta: "")
//    }
// }
//
//  BaseTemplates.swift (IMPROVED)
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//
func getBaseTemplate(
    stage: EscalationStage,
    urgency: RecoveryState.UrgencyLevel,
    clientType: Invoice.ClientType
) -> EmailTemplate {
    switch stage {
    case .friendlyReminder:
        return friendlyReminderBase(urgency: urgency)

    case .firmReminder:
        return firmReminderBase(urgency: urgency)

    case .finalNotice:
        return finalNoticeBase(clientType: clientType)

    case .formalDemandLetter:
        return formalDemandLetterBase(clientType: clientType)

    default:
        return EmailTemplate(
            subject: "",
            opener: "",
            body: "",
            cta: ""
        )
    }
}

// MARK: - FRIENDLY REMINDER: Urgency-Aware Base

private func friendlyReminderBase(
    urgency: RecoveryState.UrgencyLevel
) -> EmailTemplate {
    switch urgency {
    case .low:
        return EmailTemplate(
            subject: "",
            opener: "Hi {clientName},",
            body: """
            Just checking in on invoice #{invoiceId} for {amount}.

            This invoice was due on {dueDate} and is now {daysOverdue} days overdue. Let me know if you need anything from me to process this.
            """,
            cta: "When should I expect payment?"
        )

    case .medium:
        return EmailTemplate(
            subject: "",
            opener: "Hi {clientName},",
            body: """
            Following up on invoice #{invoiceId} for {amount}, which was due on {dueDate} and is now {daysOverdue} days overdue.

            I wanted to check whether anything is blocking payment from being processed.
            """,
            cta: "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm the expected payment timeline."
        )

    case .high:
        return EmailTemplate(
            subject: "",
            opener: "Hi {clientName},",
            body: """
            Following up on invoice #{invoiceId} for {amount}, which was due on {dueDate} and is now {daysOverdue} days overdue.

            This invoice is now significantly overdue, so I need to understand the current payment status.
            """,
            cta: "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment will be completed."
        )

    case .none:
        return EmailTemplate(subject: "", opener: "", body: "", cta: "")
    }
}

// MARK: - FIRM REMINDER: Urgency-Aware Base

// Key: This is the SECOND escalation. No response to first attempt.
// Pressure increases because silence has continued.

private func firmReminderBase(
    urgency: RecoveryState.UrgencyLevel
) -> EmailTemplate {
    switch urgency {
    case .low:
        return EmailTemplate(
            subject: "",
            opener: "Hi {clientName},",
            body: """
            I reached out earlier regarding invoice #{invoiceId} for {amount}, which was due on {dueDate}, and haven't yet heard back.

            Please let me know the expected payment timeline.
            """,
            cta: "Can you confirm when payment will be completed?"
        )

    case .medium:
        return EmailTemplate(
            subject: "",
            opener: "Hi {clientName},",
            body: """
            I've followed up regarding invoice #{invoiceId} for {amount} and still haven't received an update.

            This invoice was due on {dueDate} and is now {daysOverdue} days overdue, and I need clarity on when payment will be completed.
            """,
            cta: "Please confirm the payment timeline."
        )

    case .high:
        return EmailTemplate(
            subject: "",
            opener: "Hi {clientName},",
            body: """
            Following up again on invoice #{invoiceId} for {amount}, which was due on {dueDate} and remains unresolved.
            """,
            cta: "Please let me know where things currently stand."
        )

    case .none:
        return EmailTemplate(subject: "", opener: "", body: "", cta: "")
    }
}

// MARK: - FINAL NOTICE: Client-Type Base

private func finalNoticeBase(
    clientType: Invoice.ClientType
) -> EmailTemplate {
    switch clientType {
    case .newClient:
        return EmailTemplate(
            subject: "",
            opener: "Hi {clientName},",
            body: """
            This invoice remains unpaid despite previous follow-ups.

            Invoice #{invoiceId} for {amount} was due on {dueDate} and is now {daysOverdue} days overdue.

            If there is any issue with the invoice, the work, or the payment process, please let me know so it can be resolved.
            """,
            cta: """
            Please confirm when payment will be completed. If payment has already been initiated, please share the payment reference or expected credit date.

            If this remains unresolved, the next step will be a formal demand for payment.
            """
        )

    case .paysOnTime:
        return EmailTemplate(
            subject: "",
            opener: "Hi {clientName},",
            body: """
            Invoice #{invoiceId} for {amount} was due on {dueDate}, remains unpaid, and is now {daysOverdue} days overdue.

            This delay is unusual based on our previous payment history, so I would appreciate a clear update on the current payment status.
            """,
            cta: """
            Please confirm when payment will be completed. If payment has already been initiated, please share the payment reference or expected credit date.

            If this remains unresolved, the next step will be a formal demand for payment.
            """
        )

    case .paysLate:
        return EmailTemplate(
            subject: "",
            opener: "Hi {clientName},",
            body: """
            I understand payment can sometimes take longer, but invoice #{invoiceId} for {amount} remains unpaid after previous follow-ups.

            The invoice was due on {dueDate} and is now {daysOverdue} days overdue.
            """,
            cta: """
            Please provide a firm payment date. If payment has already been initiated, please share the payment reference or expected credit date.

            If this remains unresolved, the next step will be a formal demand for payment.
            """
        )

    case .hardToReach:
        return EmailTemplate(
            subject: "",
            opener: "Hi {clientName},",
            body: """
            I have followed up previously regarding invoice #{invoiceId} for {amount}, but I still have not received a clear response.

            The invoice was due on {dueDate} and is now {daysOverdue} days overdue.
            """,
            cta: """
            Please reply with the current payment status and confirm when payment will be completed. If payment has already been initiated, please share the payment reference or expected credit date.

            If this remains unresolved, the next step will be a formal demand for payment.
            """
        )
    }
}

// MARK: - FORMAL DEMAND: Client-Type Base

// private func formalDemandLetterBase(
//    clientType: Invoice.ClientType
// ) -> EmailTemplate {
//
//    switch clientType {
//
//    case .newClient:
//        return EmailTemplate(
//            subject: "",
//            opener: "Hi {clientName},",
//            body: """
//            This email is a formal demand for payment of invoice #{invoiceId} for {amount}.
//
//            Despite previous follow-ups, the invoice remains unpaid and is now {daysOverdue} days overdue.
//
//            Please arrange payment without further delay or provide written details of any issue preventing payment.
//            """,
//            cta: """
//            If payment has already been initiated, please share the payment reference or expected credit date. If this remains unresolved, I may need to consider external recovery options.
//            """
//        )
//
//    case .paysOnTime:
//        return EmailTemplate(
//            subject: "",
//            opener: "Hi {clientName},",
//            body: """
//            Based on our previous payment history, I had expected this invoice to be resolved without further escalation.
//
//            However, invoice #{invoiceId} for {amount} was due on {dueDate}, remains unpaid, and is now {daysOverdue} days overdue.
//
//            This email now serves as a formal demand for payment.
//            """,
//            cta: """
//            Please confirm payment without further delay or share the payment reference and expected credit date. If this remains unresolved, I may need to consider external recovery options.
//            """
//        )
//
//    case .paysLate:
//        return EmailTemplate(
//            subject: "",
//            opener: "Hi {clientName},",
//            body: """
//            Despite previous follow-ups and additional time, invoice #{invoiceId} for {amount} remains unpaid.
//
//            The invoice was due on {dueDate} and is now {daysOverdue} days overdue.
//
//            This email serves as a formal demand for payment.
//            """,
//            cta: """
//            Please confirm when payment will be completed. If payment has already been initiated, please share the payment reference or expected credit date. If this remains unresolved, I may need to consider external recovery options.
//            """
//        )
//
//    case .hardToReach:
//        return EmailTemplate(
//            subject: "",
//            opener: "Hi {clientName},",
//            body: """
//            Repeated attempts to obtain a clear response regarding invoice #{invoiceId} for {amount} have not resolved the matter.
//
//            The invoice remains unpaid and is now {daysOverdue} days overdue.
//
//            This email serves as a formal demand for payment.
//            """,
//            cta: """
//            Please reply with confirmation of payment or a definitive payment date. If this remains unresolved, I may need to consider external recovery options.
//            """
//        )
//    }
// }
private func formalDemandLetterBase(
    clientType: Invoice.ClientType
) -> EmailTemplate {
    let context: String

    switch clientType {
    case .newClient:
        context = """
        Despite previous reminders, invoice #{invoiceId} for {amount} was due on {dueDate}, remains unpaid, and is now {daysOverdue} days overdue.
        """

    case .paysOnTime:
        context = """
        Despite our previous payment history and repeated reminders, invoice #{invoiceId} for {amount} was due on {dueDate}, remains unpaid, and is now {daysOverdue} days overdue.
        """

    case .paysLate:
        context = """
        Despite previous reminders and additional time allowed for payment, invoice #{invoiceId} for {amount} was due on {dueDate}, remains unpaid, and is now {daysOverdue} days overdue.
        """

    case .hardToReach:
        context = """
        Despite previous reminders and repeated attempts to obtain a response, invoice #{invoiceId} for {amount} was due on {dueDate}, remains unpaid, and is now {daysOverdue} days overdue.
        """
    }

    return EmailTemplate(
        subject: "",
        opener: "Hi {clientName},",
        body: """
        \(context)

        This email serves as a formal demand for payment.

        Payment deadline: {paymentDeadline}

        Payment in full is required by this date.
        """,
        cta: """
        Once payment has been made, please reply with the payment reference or expected credit date.

        If payment is not received by this deadline, I may proceed with the next appropriate external recovery action without further reminder.
        """
    )
}
