import Foundation
struct RecoveryState: Identifiable {
    
    let id = UUID()   // ✅ Required for Identifiable
    
    let currentStage: EscalationStage
    let nextRecommendedStage: EscalationStage?
    let daysOverdue: Int
    let urgency: UrgencyLevel
    let recommendationReason: String
    let canEscalate: Bool
    
    let escalationExhausted: Bool
    let externalActionAvailable: Bool
    
    enum UrgencyLevel: Int {
        case none = 0
        case low
        case medium
        case high
    }
}
