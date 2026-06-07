//
//  EscalationStage.swift
//  PayChaser
//
//  Created by Prashant Bhat on 14/02/26.
//

import Foundation

enum EscalationStage: Int, Codable, CaseIterable, Identifiable {
    case awaitingPayment = 0
    case friendlyReminder
    case firmReminder
    case finalNotice
    case formalDemandLetter
    case externalAction
    case paid
    case paused
    var id: Int {
        rawValue
    }

    // MARK: - Navigation

    var next: EscalationStage? {
        EscalationStage(rawValue: rawValue + 1)
    }

    // MARK: - Display

    var displayName: String {
        switch self {
        case .awaitingPayment:
            return StaticContent.EscalationStage.awaitingPayment
        case .friendlyReminder:
            return StaticContent.EscalationLadder.friendlyReminder
        case .firmReminder:
            return StaticContent.EscalationLadder.firmReminder
        case .finalNotice:
            return StaticContent.EscalationLadder.finalNotice
        case .formalDemandLetter:
            return StaticContent.EscalationStage.formalDemandLetter
        case .externalAction:
            return StaticContent.EscalationStage.externalAction
        case .paid:
            return StaticContent.EscalationStage.paid
        case .paused:
            return StaticContent.EscalationStage.paused
        }
    }
}
