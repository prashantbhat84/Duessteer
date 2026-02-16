//
//  EscalationStage.swift
//  PayChaser
//
//  Created by Prashant Bhat on 14/02/26.
//

import Foundation

enum EscalationStage: Int, Codable, CaseIterable {
    
    case awaitingPayment = 0
    case friendlyReminder
    case firmReminder
    case finalNotice
    case formalDemandLetter
    case externalAction
    
    // MARK: - Navigation
    
    var next: EscalationStage? {
        EscalationStage(rawValue: self.rawValue + 1)
    }
    
    // MARK: - Display
    
    var displayName: String {
        switch self {
        case .awaitingPayment:
            return "Awaiting Payment"
        case .friendlyReminder:
            return "Friendly Reminder"
        case .firmReminder:
            return "Firm Reminder"
        case .finalNotice:
            return "Final Notice"
        case .formalDemandLetter:
            return "Formal Demand Letter"
        case .externalAction:
            return "External Action"
        
        }
    }
    
    var shortLabel: String {
        switch self {
        case .awaitingPayment:
            return "Stage 0"
        case .friendlyReminder:
            return "Stage 1"
        case .firmReminder:
            return "Stage 2"
        case .finalNotice:
            return "Stage 3"
        case .formalDemandLetter:
            return "Stage 4"
        case .externalAction:
            return "Stage 5"
        }
    }
}

