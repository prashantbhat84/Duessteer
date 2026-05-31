////
////  ToneModifiers.swift
////  PayChaser
////
////  Created by Prashant Bhat on 05/05/26.
////
//
//import Foundation
//
//func applyClientBehavior(
//    _ t: EmailTemplate,
//    clientType: Invoice.ClientType,
//    stage: EscalationStage
//) -> EmailTemplate {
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
//}

//
//  ToneModifiers_v2.swift (IMPROVED FOR FRIENDLY REMINDER)
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//

//import Foundation
//
//func applyClientBehavior(
//    _ t: EmailTemplate,
//    clientType: Invoice.ClientType,
//    stage: EscalationStage
//) -> EmailTemplate {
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
//}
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
    stage: EscalationStage
) -> EmailTemplate {

    var template = t

    switch clientType {

    // MARK: - PAYS ON TIME
    // Tone: Soft, acknowledges good history, builds trust
    case .paysOnTime:
        if stage == .friendlyReminder {
            // Replace generic "let me know" with acknowledgment
            template.body = template.body.replacingOccurrences(
                of: "Let me know if you need anything from me to process this.",
                with: "This seems unusual based on our previous experience, so I just wanted to check in again."
            )
            // Gentle CTA
            template.cta = "Just confirming this is on your radar."
        }
        else if stage == .firmReminder {

            template.body += """

            This seems unusual based on our previous experience, so I wanted to follow up again directly.
            """

            template.cta =
            "Please let me know where things currently stand."
        }

    // MARK: - PAYS LATE
    // Tone: Patient but realistic, acknowledges pattern
    case .paysLate:
        if stage == .friendlyReminder {
            // Acknowledge their reality
            template.body = template.body.replacingOccurrences(
                of: "Let me know if you need anything from me to process this.",
                with: "I understand payment takes time on your end — I just need to know the timeline."
            )
            // Practical CTA
            template.cta = "When can I realistically expect this?"
        }
        else if stage == .firmReminder {

            template.body += """

            I understand your payment process can sometimes take longer, but I need a clearer timeline at this stage.
            """

            template.cta =
            "Please confirm when payment is expected."
        }

    // MARK: - HARD TO REACH
    // Tone: Direct, addresses communication barrier
    case .hardToReach:
        if stage == .friendlyReminder {
            // Acknowledge communication challenge, be direct
            template.body = template.body.replacingOccurrences(
                of: "Let me know if you need anything from me to process this.",
                with: "I'm reaching out directly since I haven't heard back before."
            )
            // Direct CTA
            template.cta = "Please reply with the payment date."
        }
        else if stage == .firmReminder {

            template.body += """

            I haven't been able to get a response on earlier follow-ups.
            """

            template.cta =
            "Please respond with an update on payment status."
        }

    // MARK: - NEW CLIENT
    // Tone: Helpful, professional, building relationship
    case .newClient:
        if stage == .friendlyReminder {
            // Make it about helping them succeed
            template.body = template.body.replacingOccurrences(
                of: "Let me know if you need anything from me.",
                with: "If anything is unclear about the invoice or the work, please let me know."
            )
        }
        else if stage == .firmReminder {

            template.body += """

            I've reached out previously and wanted to follow up again. If there's an issue with the invoice or the work, please let me know so we can resolve it.
            """

            template.cta =
            "Please confirm the payment timeline."
        }
    }

    return template
}
