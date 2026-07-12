////
////  ToneModifiers.swift
////  PayChaser
////
////  Created by Prashant Bhat on 05/05/26.
////
//
// import Foundation
//
// func applyClientBehavior(
//    _ t: EmailTemplate,
//    clientType: Invoice.ClientType,
//    stage: EscalationStage
// ) -> EmailTemplate {
//
//    var template = t
//
//    switch clientType {
//
//    case .paysOnTime:
//        if stage == .friendlyReminder {
//            template.opener = template.opener.replacingOccurrences(of: "Hi,", with: "Hi —")
//        }
//
//    case .paysLate:
//        if stage.rawValue >= EscalationStage.firmReminder.rawValue {
//            template.body += "\n\nWe’ve seen delays earlier, so just flagging this."
//        }
//
//    case .hardToReach:
//        if stage.rawValue >= EscalationStage.firmReminder.rawValue {
//            template.body += "\n\nI haven’t heard back on earlier messages."
//        }
//
//    case .newClient:
//        if stage == .friendlyReminder {
//            template.body += "\n\nLet me know if anything is unclear."
//        }
//
//    }
//
//    return template
// }

//
//  ToneModifiers_v2.swift (IMPROVED FOR FRIENDLY REMINDER)
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//

// import Foundation
//
// func applyClientBehavior(
//    _ t: EmailTemplate,
//    clientType: Invoice.ClientType,
//    stage: EscalationStage
// ) -> EmailTemplate {
//
//    var template = t
//
//    switch clientType {
//
//    // MARK: - PAYS ON TIME
//    // Tone: Soft, acknowledges good history, builds trust
//    case .paysOnTime:
//        if stage == .friendlyReminder {
//            // Replace generic "let me know" with acknowledgment
//            template.body = template.body.replacingOccurrences(
//                of: "Let me know if you need anything from me.",
//                with: "This isn't typical for us — let me know if anything is unclear."
//            )
//            // Gentle CTA
//            template.cta = "Just confirming this is on your radar."
//        }
//
//    // MARK: - PAYS LATE
//    // Tone: Patient but realistic, acknowledges pattern
//    case .paysLate:
//        if stage == .friendlyReminder {
//            // Acknowledge their reality
//            template.body = template.body.replacingOccurrences(
//                of: "Let me know if you need anything from me.",
//                with: "I understand payment takes time on your end — I just need to know the timeline."
//            )
//            // Practical CTA
//            template.cta = "When can I realistically expect this?"
//        }
//        else if stage.rawValue >= EscalationStage.firmReminder.rawValue {
//            // By firmReminder+, reference history
//            template.body += "\n\nI've seen delays with you before, so I need a firm timeline this time."
//        }
//
//    // MARK: - HARD TO REACH
//    // Tone: Direct, addresses communication barrier
//    case .hardToReach:
//        if stage == .friendlyReminder {
//            // Acknowledge communication challenge, be direct
//            template.body = template.body.replacingOccurrences(
//                of: "Let me know if you need anything from me.",
//                with: "I'm reaching out directly since I haven't heard back before."
//            )
//            // Direct CTA
//            template.cta = "Please reply with the payment date."
//        }
//        else if stage.rawValue >= EscalationStage.firmReminder.rawValue {
//            // By firmReminder+, reference unresponsiveness
//            template.body += "\n\nI've tried reaching you multiple times without response."
//        }
//
//    // MARK: - NEW CLIENT
//    // Tone: Helpful, professional, building relationship
//    case .newClient:
//        if stage == .friendlyReminder {
//            // Make it about helping them succeed
//            template.body = template.body.replacingOccurrences(
//                of: "Let me know if you need anything from me.",
//                with: "If anything is unclear about the invoice or the work, please let me know."
//            )
//        }
//
//    default:
//        break
//    }
//
//    return template
// }
//
//  ToneModifiers_v2.swift (IMPROVED FOR FRIENDLY REMINDER)
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//

import Foundation

func applyClientBehavior(
    _ t: EmailTemplate,
    clientType: Invoice.ClientType,
    stage: EscalationStage,
    urgency: RecoveryState.UrgencyLevel
) -> EmailTemplate {
    var template = t

    switch clientType {
    // MARK: - PAYS ON TIME

    // Tone: Soft, acknowledges good history, builds trust
    case .paysOnTime:
        if stage == .friendlyReminder {
            switch urgency {
            case .low:
                template.body = template.body.replacingOccurrences(
                    of:
                    "This invoice was due on {dueDate} and is now {daysOverdue} days overdue. Let me know if you need anything from me to process this.",
                    with:
                    "This invoice was due on {dueDate} and is now {daysOverdue} days overdue. Thisseems unusual based on our previous experience, so I wanted to check whether payment is already in process."
                )

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, a quick update on the expected payment date would help."

            case .medium:
                template.body = template.body.replacingOccurrences(
                    of:
                    "I wanted to check whether anything is blocking payment from being processed.",
                    with:
                    "This seems unusual based on our previous experience, so I wanted to check whether anything is blocking payment from being processed."
                )

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, a quick update on the expected payment date would help."

            case .high:
                template.body = template.body.replacingOccurrences(
                    of:
                    "This invoice is now significantly overdue, so I need to understand the current payment status.",
                    with:
                    "This seems unusual based on our previous experience, but this invoice is now significantly overdue. I need to understand the current payment status."
                )

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment will be completed."

            case .none:
                break
            }
        } else if stage == .firmReminder {
            switch urgency {
            case .low:
                template.body = template.body.replacingOccurrences(
                    of: "Please let me know the expected payment timeline.",
                    with:
                    "This seems unusual based on our previous experience, so I wanted to check whether payment is already in process."
                )

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, a quick update on the expected payment date would help."

            case .medium:
                template.body = template.body.replacingOccurrences(
                    of:
                    "This invoice was due on {dueDate} and is now {daysOverdue} days overdue, and I need clarity on when payment will be completed.",
                    with:
                    "This invoice was due on {dueDate} and is now {daysOverdue} days overdue. This seems unusual based on our previous experience, so I wanted to check whether anything is blocking payment or if it is already in process."
                )

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm the expected payment date."

            case .high:
                template.body = template.body.replacingOccurrences(
                    of:
                    "Following up again on invoice #{invoiceId} for {amount}, which was due on {dueDate} and remains unresolved.",
                    with:
                    "Following up again on invoice #{invoiceId} for {amount}, which was due on {dueDate}, is now {daysOverdue} days overdue, and remains unresolved."
                )

                template.body += """

                This seems unusual based on our previous experience, but I need a clear update at this stage.
                """

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment will be completed."

            case .none:
                break
            }
        } else if stage == .finalNotice {
            switch urgency {
            case .low:
                template.subject = "Overdue invoice — update needed"
                template.body = """
                This invoice remains unpaid despite previous follow-ups.

                Invoice #{invoiceId} for {amount} was due on {dueDate} and is now {daysOverdue} days overdue.

                This seems unusual based on our previous experience, so I wanted to check whether payment is already in process or if anything is blocking it.
                """

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm the expected payment date."

            case .medium:
                template.subject = "Overdue invoice — update needed"
                template.body = """
                This invoice remains unpaid despite previous follow-ups.

                Invoice #{invoiceId} for {amount} was due on {dueDate} and is now {daysOverdue} days overdue.

                This is unusual based on our previous experience, so I need a clear update on the current payment status.
                """

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment will be completed."

            case .high:
                template.subject = "This invoice needs attention"
                template.body = """
                This invoice remains unpaid despite previous follow-ups.

                Invoice #{invoiceId} for {amount} was due on {dueDate} and is now {daysOverdue} days overdue.

                This is now significantly overdue, which is unusual based on our previous experience.. I need a clear update on the current payment status.

                If I do not receive a clear response, I may need to move to the next recovery step.
                """

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment will be completed."

            case .none:
                break
            }
        }

    // MARK: - PAYS LATE

    // Tone: Patient but realistic, acknowledges pattern
    case .paysLate:
        if stage == .friendlyReminder {
            switch urgency {
            case .low:
                template.body = template.body.replacingOccurrences(
                    of:
                    "This invoice was due on {dueDate} and is now {daysOverdue} days overdue. Let me know if you need anything from me to process this.",
                    with:
                    "This invoice was due on {dueDate} and is now {daysOverdue} days overdue. I understand payment can take some time on your end, so I wanted to check the current status."
                )

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please let me know the expected payment timeline."

            case .medium:
                template.body = template.body.replacingOccurrences(
                    of:
                    "I wanted to check whether anything is blocking payment from being processed.",
                    with:
                    "I understand payment can sometimes take time on your end, but this invoice is now {daysOverdue} days overdue, so I need a clearer update on the current payment status."
                )

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please let me know the expected payment timeline."

            case .high:
                template.body = template.body.replacingOccurrences(
                    of:
                    "This invoice is now significantly overdue, so I need to understand the current payment status.",
                    with:
                    "This invoice is now significantly overdue, so I need a clear update on the current payment status."
                )

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment will be completed."

            case .none:
                break
            }
        } else if stage == .firmReminder {
            switch urgency {
            case .low:
                template.body = template.body.replacingOccurrences(
                    of: "Please let me know the expected payment timeline.",
                    with:
                    "I understand your payment process can sometimes take longer, but I need a clear expected payment date at this stage."
                )

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment is expected."

            case .medium:
                template.body = template.body.replacingOccurrences(
                    of:
                    "This invoice was due on {dueDate} and is now {daysOverdue} days overdue, and I need clarity on when payment will be completed.",
                    with:
                    "This invoice was due on {dueDate} and is now {daysOverdue} days overdue. I understand your payment process can sometimes take longer, but I need a clear update on when payment will be completed."
                )

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment will be completed."

            case .high:
                template.body = template.body.replacingOccurrences(
                    of:
                    "Following up again on invoice #{invoiceId} for {amount}, which was due on {dueDate} and remains unresolved.",
                    with:
                    "Following up again on invoice #{invoiceId} for {amount}, which was due on {dueDate}, is now {daysOverdue} days overdue, and remains unresolved."
                )

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment will be completed."

            case .none:
                break
            }
        }

    // MARK: - HARD TO REACH

    // Tone: Direct, addresses communication barrier
    case .hardToReach:
        if stage == .friendlyReminder {
            switch urgency {
            case .low:
                template.body = template.body.replacingOccurrences(
                    of:
                    "This invoice was due on {dueDate} and is now {daysOverdue} days overdue. Let me know if you need anything from me to process this.",
                    with:
                    "This invoice was due on {dueDate} and is now {daysOverdue} days overdue. I'm reaching out directly because it has sometimes been difficult to get updates in the past."
                )

                template.cta =
                    "Please reply with the current payment status. If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm the expected payment date."

            case .medium:
                template.body = template.body.replacingOccurrences(
                    of:
                    "I wanted to check whether anything is blocking payment from being processed.",
                    with:
                    "I need a clear update on the current payment status, as it has sometimes been difficult to get responses in the past."
                )

                template.cta =
                    "Please reply with the current payment status. If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm the expected payment date."

            case .high:
                template.body = template.body.replacingOccurrences(
                    of:
                    "This invoice is now significantly overdue, so I need to understand the current payment status.",
                    with:
                    "This invoice is now significantly overdue, and I need a clear response on the current payment status."
                )

                template.cta =
                    "Please reply with the current payment status. If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment will be completed."

            case .none:
                break
            }
        }

        else if stage == .firmReminder {
            switch urgency {
            case .low:
                template.body = template.body.replacingOccurrences(
                    of: "\n\nPlease let me know the expected payment timeline.",
                    with: ""
                )

                template.cta =
                    "Please reply with the current payment status. If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm the expected payment date."

            case .medium:
                template.body = template.body.replacingOccurrences(
                    of:
                    "This invoice was due on {dueDate} and is now {daysOverdue} days overdue, and I need clarity on when payment will be completed.",
                    with:
                    "This invoice was due on {dueDate} and is now {daysOverdue} days overdue. Since it has been difficult to get responses, I need a clear update on when payment will be completed."
                )

                template.cta =
                    "Please reply with the current payment status. If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm the expected payment date."

            case .high:
                template.body = template.body.replacingOccurrences(
                    of:
                    "Following up again on invoice #{invoiceId} for {amount}, which was due on {dueDate} and remains unresolved.",
                    with:
                    "Following up again on invoice #{invoiceId} for {amount}, which was due on {dueDate}, is now {daysOverdue} days overdue, and remains unresolved."
                )

                template.cta =
                    "Please reply with the current payment status. If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment will be completed."

            case .none:
                break
            }
        }

    // MARK: - NEW CLIENT

    // Tone: Helpful, professional, building relationship
    case .newClient:
        if stage == .friendlyReminder {
            template.body = template.body.replacingOccurrences(
                of: "Let me know if you need anything from me to process this.",
                with:
                "If anything is unclear about the invoice or the work, please let me know."
            )
        } else if stage == .firmReminder {
            switch urgency {
            case .low:
                template.body = template.body.replacingOccurrences(
                    of: "Please let me know the expected payment timeline.",
                    with:
                    "If there is any issue with the invoice, submitted work, or payment process, please let me know so we can resolve it."
                )

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm the expected payment timeline."

            case .medium:
                template.body = template.body.replacingOccurrences(
                    of:
                    "This invoice was due on {dueDate} and is now {daysOverdue} days overdue, and I need clarity on when payment will be completed.",
                    with:
                    "This invoice was due on {dueDate} and is now {daysOverdue} days overdue. If there is any issue with the invoice, submitted work, or payment process, please let me know so we can resolve it. Otherwise, I need clarity on when payment will be completed."
                )

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm the expected payment timeline."

            case .high:
                template.body = template.body.replacingOccurrences(
                    of:
                    "Following up again on invoice #{invoiceId} for {amount}, which was due on {dueDate} and remains unresolved.",
                    with:
                    "Following up again on invoice #{invoiceId} for {amount}, which was due on {dueDate}, is now {daysOverdue} days overdue, and remains unresolved."
                )

                template.body += """

                If there is any issue with the invoice, submitted work, or payment process, please let me know immediately so we can resolve it.
                """

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment will be completed."

            case .none:
                break
            }
        } else if stage == .finalNotice {
            switch urgency {
            case .low:
                template.body = """
                This invoice remains unpaid despite previous follow-ups.

                Invoice #{invoiceId} for {amount} was due on {dueDate} and is now {daysOverdue} days overdue.

                If there is any issue with the invoice, submitted work, or payment process, please let me know so we can resolve it.
                """

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment will be completed."

            case .medium:
                template.body = """
                This invoice remains unpaid despite previous follow-ups.

                Invoice #{invoiceId} for {amount} was due on {dueDate} and is now {daysOverdue} days overdue.

                If there is any issue with the invoice, submitted work, or payment process, please let me know immediately so we can resolve it.
                """

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment will be completed."

            case .high:
                template.body = """
                This invoice remains unpaid despite previous follow-ups.

                Invoice #{invoiceId} for {amount} was due on {dueDate} and is now {daysOverdue} days overdue.

                If there is any issue with the invoice, submitted work, or payment process, please let me know immediately so we can resolve it.

                If I do not receive a clear response, I may need to move to the next recovery step.
                """

                template.cta =
                    "If payment has already been initiated, please share the payment reference or expected credit date. Otherwise, please confirm when payment will be completed."

            case .none:
                break
            }
        }
    }

    return template
}
