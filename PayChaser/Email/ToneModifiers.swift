//
//  ToneModifiers.swift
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

    case .paysOnTime:
        if stage == .friendlyReminder {
            template.opener = template.opener.replacingOccurrences(of: "Hi,", with: "Hi —")
        }

    case .paysLate:
        if stage.rawValue >= EscalationStage.firmReminder.rawValue {
            template.body += "\n\nWe’ve seen delays earlier, so just flagging this."
        }

    case .hardToReach:
        if stage.rawValue >= EscalationStage.firmReminder.rawValue {
            template.body += "\n\nI haven’t heard back on earlier messages."
        }

    case .newClient:
        template.body += "\n\nLet me know if anything is unclear."
    }

    return template
}
