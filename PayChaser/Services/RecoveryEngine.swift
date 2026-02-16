import Foundation

struct RecoveryEngine {
    
    func evaluate(invoice: Invoice, now: Date = Date()) -> RecoveryState {
        
        let daysOverdue = calculateDaysOverdue(invoice: invoice, now: now)
        let currentStage = invoice.escalationStage
        
        if invoice.paidAt != nil {
            return RecoveryState(
                currentStage: currentStage,
                nextRecommendedStage: nil,
                daysOverdue: 0,
                urgency: .none,
                recommendationReason: "Invoice marked as paid.",
                canEscalate: false
            )
        }
        
        if daysOverdue <= 0 {
            return RecoveryState(
                currentStage: currentStage,
                nextRecommendedStage: nil,
                daysOverdue: 0,
                urgency: .none,
                recommendationReason: "Invoice not yet overdue.",
                canEscalate: false
            )
        }
        
        let urgency = computeUrgency(daysOverdue: daysOverdue)
        
        switch currentStage {
            
        case .awaitingPayment:
            if daysOverdue >= 3 {
                return buildState(
                    currentStage: currentStage,
                    next: .friendlyReminder,
                    daysOverdue: daysOverdue,
                    urgency: urgency,
                    reason: "Invoice is \(daysOverdue) days overdue. Friendly Reminder recommended."
                )
            }
            
        case .friendlyReminder:
            if daysSinceLastEscalation(invoice, now) >= 5 {
                return buildState(
                    currentStage: currentStage,
                    next: .firmReminder,
                    daysOverdue: daysOverdue,
                    urgency: urgency,
                    reason: "No response after Friendly Reminder. Firm Reminder recommended."
                )
            }
            
        case .firmReminder:
            if daysSinceLastEscalation(invoice, now) >= 5 {
                return buildState(
                    currentStage: currentStage,
                    next: .finalNotice,
                    daysOverdue: daysOverdue,
                    urgency: urgency,
                    reason: "Payment still pending. Final Notice recommended."
                )
            }
            
        case .finalNotice:
            if daysSinceLastEscalation(invoice, now) >= 3 {
                return buildState(
                    currentStage: currentStage,
                    next: .formalDemandLetter,
                    daysOverdue: daysOverdue,
                    urgency: urgency,
                    reason: "Deadline passed. Formal Demand Letter recommended."
                )
            }
            
        case .formalDemandLetter:
            return RecoveryState(
                currentStage: currentStage,
                nextRecommendedStage: nil,
                daysOverdue: daysOverdue,
                urgency: .high,
                recommendationReason: "Final escalation stage reached.",
                canEscalate: false
            )
            
        case .externalAction:
            return RecoveryState(
                currentStage: currentStage,
                nextRecommendedStage: nil,
                daysOverdue: daysOverdue,
                urgency: .high,
                recommendationReason: "Invoice has moved to external action.",
                canEscalate: false
            )
        }
        
        // 🔥 REQUIRED fallback
        return RecoveryState(
            currentStage: currentStage,
            nextRecommendedStage: nil,
            daysOverdue: daysOverdue,
            urgency: urgency,
            recommendationReason: "Waiting before next escalation step.",
            canEscalate: false
        )
    }
    
    
    // MARK: - Helpers
    
    private func calculateDaysOverdue(invoice: Invoice, now: Date) -> Int {
        guard invoice.paidAt == nil else { return 0 }
        guard now > invoice.dueDate else { return 0 }
        return Calendar.current.dateComponents([.day], from: invoice.dueDate, to: now).day ?? 0
    }
    
    private func daysSinceLastEscalation(_ invoice: Invoice, _ now: Date) -> Int {
        guard let last = invoice.lastEscalationSentAt else { return 0 }
        return Calendar.current.dateComponents([.day], from: last, to: now).day ?? 0
    }
    
    private func computeUrgency(daysOverdue: Int) -> RecoveryState.UrgencyLevel {
        switch daysOverdue {
        case 1...7:
            return .low
        case 8...21:
            return .medium
        default:
            return .high
        }
    }
    
    private func buildState(
        currentStage: EscalationStage,
        next: EscalationStage,
        daysOverdue: Int,
        urgency: RecoveryState.UrgencyLevel,
        reason: String
    ) -> RecoveryState {
        return RecoveryState(
            currentStage: currentStage,
            nextRecommendedStage: next,
            daysOverdue: daysOverdue,
            urgency: urgency,
            recommendationReason: reason,
            canEscalate: true
        )
    }
}

