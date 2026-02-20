import Foundation

struct RecoveryEngine {
    
    func evaluate(invoice: Invoice, now: Date = Date()) -> RecoveryState {
        
        let daysOverdue = calculateDaysOverdue(invoice: invoice, now: now)
        let currentStage = invoice.escalationStage
        
        // MARK: - Paid Logic
        
        if invoice.paidAt != nil {
            return RecoveryState(
                currentStage: currentStage,
                nextRecommendedStage: nil,
                daysOverdue: 0,
                urgency: .none,
                recommendationReason: "Invoice marked as paid.",
                canEscalate: false,
                escalationExhausted: false,
                externalActionAvailable: false
            )
        }
        
        // MARK: - Not Overdue
        
        if daysOverdue <= 0 {
            return RecoveryState(
                currentStage: currentStage,
                nextRecommendedStage: nil,
                daysOverdue: 0,
                urgency: .none,
                recommendationReason: "Invoice not yet overdue.",
                canEscalate: false,
                escalationExhausted: false,
                externalActionAvailable: false
            )
        }
        
        let urgency = computeUrgency(daysOverdue: daysOverdue)
        
        // MARK: - Formal Demand Special Logic
        
        if currentStage == .formalDemandLetter {
            return handleFormalDemand(invoice: invoice,
                                      daysOverdue: daysOverdue,
                                      urgency: urgency,
                                      now: now)
        }
        
        // MARK: - Determine Target Stage Based on Overdue Range
        
        let targetStage = stageFor(daysOverdue: daysOverdue)
        
        // Never downgrade
        if targetStage.rawValue <= currentStage.rawValue {
            return RecoveryState(
                currentStage: currentStage,
                nextRecommendedStage: nil,
                daysOverdue: daysOverdue,
                urgency: urgency,
                recommendationReason: "Current escalation level appropriate for overdue duration.",
                canEscalate: false,
                escalationExhausted: false,
                externalActionAvailable: false
            )
        }
        
        // Never skip forward more than one stage
        let nextStage = EscalationStage(rawValue: currentStage.rawValue + 1)
        
        guard let safeNext = nextStage else {
            return fallbackState(currentStage: currentStage,
                                 daysOverdue: daysOverdue,
                                 urgency: urgency)
        }
        
        // Prevent same-day repeat escalation
        if isSameDayEscalation(invoice: invoice, now: now) {
            return RecoveryState(
                currentStage: currentStage,
                nextRecommendedStage: nil,
                daysOverdue: daysOverdue,
                urgency: urgency,
                recommendationReason: "Escalation already sent today.",
                canEscalate: false,
                escalationExhausted: false,
                externalActionAvailable: false
            )
        }
        
        return buildState(
            currentStage: currentStage,
            next: safeNext,
            daysOverdue: daysOverdue,
            urgency: urgency,
            reason: "Invoice is \(daysOverdue) days overdue. Escalation recommended."
        )
    }
    
    
    // MARK: - Helpers
    
    private func calculateDaysOverdue(invoice: Invoice, now: Date) -> Int {
        guard invoice.paidAt == nil else { return 0 }
        guard now > invoice.dueDate else { return 0 }
        
        let days = Calendar.current.dateComponents([.day], from: invoice.dueDate, to: now).day ?? 0
        return max(days, 0)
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
    
    private func stageFor(daysOverdue: Int) -> EscalationStage {
        switch daysOverdue {
        case 1...7:
            return .friendlyReminder
        case 8...14:
            return .firmReminder
        case 15...29:
            return .finalNotice
        default:
            return .formalDemandLetter
        }
    }
    
    private func isSameDayEscalation(invoice: Invoice, now: Date) -> Bool {
        guard let last = invoice.lastEscalationSentAt else { return false }
        return Calendar.current.isDate(last, inSameDayAs: now)
    }
    
    private func handleFormalDemand(
        invoice: Invoice,
        daysOverdue: Int,
        urgency: RecoveryState.UrgencyLevel,
        now: Date
    ) -> RecoveryState {
        
        guard let deadline = invoice.formalDemandDeadline else {
            return RecoveryState(
                currentStage: .formalDemandLetter,
                nextRecommendedStage: nil,
                daysOverdue: daysOverdue,
                urgency: urgency,
                recommendationReason: "Formal Demand issued. Awaiting deadline.",
                canEscalate: false,
                escalationExhausted: false,
                externalActionAvailable: false
            )
        }
        
        if now <= deadline {
            return RecoveryState(
                currentStage: .formalDemandLetter,
                nextRecommendedStage: nil,
                daysOverdue: daysOverdue,
                urgency: urgency,
                recommendationReason: "Formal Demand deadline pending.",
                canEscalate: false,
                escalationExhausted: false,
                externalActionAvailable: false
            )
        }
        
        return RecoveryState(
            currentStage: .formalDemandLetter,
            nextRecommendedStage: nil,
            daysOverdue: daysOverdue,
            urgency: urgency,
            recommendationReason: "Formal Demand deadline passed. External action available.",
            canEscalate: false,
            escalationExhausted: true,
            externalActionAvailable: true
        )
    }
    
    private func fallbackState(
        currentStage: EscalationStage,
        daysOverdue: Int,
        urgency: RecoveryState.UrgencyLevel
    ) -> RecoveryState {
        return RecoveryState(
            currentStage: currentStage,
            nextRecommendedStage: nil,
            daysOverdue: daysOverdue,
            urgency: urgency,
            recommendationReason: "No escalation change required.",
            canEscalate: false,
            escalationExhausted: false,
            externalActionAvailable: false
        )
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
            canEscalate: true,
            escalationExhausted: false,
            externalActionAvailable: false
        )
    }
}
