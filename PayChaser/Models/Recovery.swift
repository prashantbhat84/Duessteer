import Foundation

struct RecoveryState: Identifiable {
    let id: UUID
    let currentStage: EscalationStage
    let nextRecommendedStage: EscalationStage?
    let daysOverdue: Int
    let urgency: UrgencyLevel
    let recommendationReason: String
    let canEscalate: Bool
    let escalationExhausted: Bool
    let externalActionAvailable: Bool
    ///    let recommendedMessage: String?
      let nextAvailableDate: Date?
//    let templateKey: TemplateKey?

    
    // NEW: Explicit status for the UI
    let status: RecoveryStatus
   
    enum RecoveryStatus {
        case active // Normal flow
        case waiting // Waiting for a deadline or grace period
        case actionRequired // Ready to move to the next stage
        case externalReady // Ready for legal/collection
        case completed // Paid or finished
    }

    enum UrgencyLevel: Int, Comparable {
        case none = 0, low, medium, high

        static func < (lhs: RecoveryState.UrgencyLevel, rhs: RecoveryState.UrgencyLevel) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }
}

extension RecoveryState {
    var isDueForAction: Bool {
        canEscalate && nextRecommendedStage != nil
    }
}
