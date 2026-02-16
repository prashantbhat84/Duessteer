//
//  Recovery.swift
//  PayChaser
//
//  Created by Prashant Bhat on 14/02/26.
//

import Foundation

struct RecoveryState {
    
    let currentStage: EscalationStage
    let nextRecommendedStage: EscalationStage?
    let daysOverdue: Int
    let urgency: UrgencyLevel
    let recommendationReason: String
    let canEscalate: Bool
    
    enum UrgencyLevel: Int {
        case none = 0
        case low
        case medium
        case high
    }
}

