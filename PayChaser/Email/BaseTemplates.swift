//
//  BaseTemplates.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//

func getBaseTemplate(stage: EscalationStage) -> EmailTemplate {

    switch stage {

    case .friendlyReminder:
        return EmailTemplate(
            subject: "",
            opener: "Hi {clientName},",
            body: """
    Just checking in regarding invoice #{invoiceId} for {amount}, which is now {daysOverdue} days overdue.

    I understand things can slip through — just wanted to make sure this is on your radar.
    """,
            cta: "Let me know if this is already in process or if you need anything from my side."
        )
    case .firmReminder:
        return EmailTemplate(
            subject: "",
            opener: "Following up — invoice #{invoiceId} is now overdue.",
            body: "I wanted to check where things stand on this.",
            cta: "Could you share a quick update?"
        )

    case .finalNotice:
        return EmailTemplate(
            subject: "",
            opener: "This invoice is still pending.",
            body: "It’s been outstanding for some time and needs attention.",
            cta: "Please confirm when this will be resolved."
        )

    case .formalDemandLetter:
        return EmailTemplate(
            subject: "",
            opener: "This invoice remains unpaid.",
            body: "Despite previous follow-ups, this has not yet been settled.",
            cta: "Please respond with an update or confirm payment."
        )

    default:
        return EmailTemplate(subject: "", opener: "", body: "", cta: "")
    }
}
