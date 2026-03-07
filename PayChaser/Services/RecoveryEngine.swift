import Foundation

struct RecoveryEngine {
    
    func evaluate(invoice: Invoice, now: Date = Date()) -> RecoveryState {
        // Rule 18: Normalize time to start of day for deterministic logic
        let today = Calendar.current.startOfDay(for: now)
        
        let daysOverdue = calculateDaysOverdue(invoice: invoice, now: today)
        let currentStage = invoice.escalationStage
        
        // MARK: 1. Paid Rule (Rule 6)
        if invoice.paidAt != nil {
            return RecoveryState(
                currentStage: currentStage,
                nextRecommendedStage: nil,
                daysOverdue: 0,
                urgency: .none,
                recommendationReason: "Invoice marked as paid.",
                canEscalate: false,
                escalationExhausted: true,
                externalActionAvailable: false,
                status: .completed
            )
        }
        
        // MARK: 2. Not Overdue Rule (Rule 7)
        if daysOverdue <= 0 {
            return RecoveryState(
                currentStage: currentStage,
                nextRecommendedStage: nil,
                daysOverdue: 0,
                urgency: .none,
                recommendationReason: "Invoice not yet overdue.",
                canEscalate: false,
                escalationExhausted: false,
                externalActionAvailable: false,
                status: .waiting
            )
        }
        
        let urgency = computeUrgency(daysOverdue: daysOverdue)
        
        // MARK: 3. Formal Demand Handling (Rule 13 & 15)
        if currentStage == .formalDemandLetter {
            return handleFormalDemand(
                invoice: invoice,
                daysOverdue: daysOverdue,
                urgency: urgency,
                now: today
            )
        }
        
        // MARK: 4. Determine Target Stage (Rule 8)
        let targetStage = stageFor(daysOverdue: daysOverdue)
        
        // MARK: 5. Stage Downgrade Protection (Rule 9)
        if targetStage.rawValue <= currentStage.rawValue {
            return RecoveryState(
                currentStage: currentStage,
                nextRecommendedStage: nil,
                daysOverdue: daysOverdue,
                urgency: urgency,
                recommendationReason: "Current escalation stage appropriate.",
                canEscalate: false,
                escalationExhausted: false,
                externalActionAvailable: false,
                status: .waiting
            )
        }
        
        // MARK: 6. Stage Skip Protection (Rule 10)
        let nextStageRaw = min(currentStage.rawValue + 1, targetStage.rawValue)
        guard let nextStage = EscalationStage(rawValue: nextStageRaw) else {
            return fallbackState(currentStage: currentStage, daysOverdue: daysOverdue, urgency: urgency)
        }
        
        // MARK: 7. Same-Day Protection (Rule 11)
        let sameDay = isSameDayEscalation(invoice: invoice, now: today)
        
        return RecoveryState(
            currentStage: currentStage,
            nextRecommendedStage: nextStage,
            daysOverdue: daysOverdue,
            urgency: urgency,
            recommendationReason: buildReason(daysOverdue: daysOverdue),
            canEscalate: !sameDay,
            escalationExhausted: false,
            externalActionAvailable: false,
            status: sameDay ? .waiting : .actionRequired
        )
    }
    
    // MARK: - Private Helpers
    
    private func calculateDaysOverdue(invoice: Invoice, now: Date) -> Int {
        let calendar = Calendar.current
        let dueDate = calendar.startOfDay(for: invoice.dueDate)
        
        guard let computedDueDate = calendar.date(byAdding: .day, value: invoice.gracePeriod, to: dueDate) else { return 0 }
        
        if now <= computedDueDate { return 0 }
        
        let components = calendar.dateComponents([.day], from: computedDueDate, to: now)
        return max(components.day ?? 0, 0)
    }
    
    private func computeUrgency(daysOverdue: Int) -> RecoveryState.UrgencyLevel {
        switch daysOverdue {
        case 1...7: return .low
        case 8...29: return .medium
        case 30...: return .high
        default: return .none
        }
    }
    
    private func stageFor(daysOverdue: Int) -> EscalationStage {
        switch daysOverdue {
        case 1...7: return .friendlyReminder
        case 8...14: return .firmReminder
        case 15...29: return .finalNotice
        default: return .formalDemandLetter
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
                recommendationReason: "Awaiting formal demand deadline.",
                canEscalate: false,
                escalationExhausted: false,
                externalActionAvailable: false,
                status: .waiting
            )
        }
        
        let normalizedDeadline = Calendar.current.startOfDay(for: deadline)
        
        if now <= normalizedDeadline {
            return RecoveryState(
                currentStage: .formalDemandLetter,
                nextRecommendedStage: nil,
                daysOverdue: daysOverdue,
                urgency: urgency,
                recommendationReason: "Deadline pending.",
                canEscalate: false,
                escalationExhausted: false,
                externalActionAvailable: false,
                status: .waiting
            )
        }
        
        // Rule 13C: Deadline Passed
        return RecoveryState(
            currentStage: .formalDemandLetter,
            nextRecommendedStage: nil,
            daysOverdue: daysOverdue,
            urgency: urgency,
            recommendationReason: "Deadline passed. External recovery available.",
            canEscalate: false,
            escalationExhausted: true,
            externalActionAvailable: true,
            status: .externalReady
        )
    }
    
    private func buildReason(daysOverdue: Int) -> String {
        return "Invoice is \(daysOverdue) days overdue. Escalation recommended."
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
            externalActionAvailable: false,
            status: .waiting
        )
    }
}
