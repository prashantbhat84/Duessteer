import Foundation

struct RecoveryEngine {

    func evaluate(invoice: Invoice, now: Date = Date(), overrideUnits: Int? = nil) -> RecoveryState {
        let currentStage = invoice.escalationStage

        // 1. Paid Protection
        if invoice.paidAt != nil {
            return generateState(
                invoice: invoice,
                stage: currentStage,
                status: .completed,
                reason: "Invoice marked as paid."
            )
        }

        // 2. Pause Handling (kept as-is, can be refined later)
        if invoice.isPaused {
            return handlePauseLogic(invoice: invoice, now: now)
        }

        // 3. Days Overdue
        let daysOverdue = overrideUnits ?? calculateDaysOverdue(invoice: invoice, now: now)

        // 4. Not overdue
        if daysOverdue <= 0 {
            return generateState(
                invoice: invoice,
                stage: .awaitingPayment,
                status: .waiting,
                reason: "Invoice not yet overdue."
            )
        }

        // 5. Urgency
        let urgency = computeUrgency(
            daysOverdue: daysOverdue,
            clientType: invoice.clientType
        )

        // 6. Formal Demand Handling
        if currentStage == .formalDemandLetter {
            return handleFormalDemand(
                invoice: invoice,
                daysOverdue: daysOverdue,
                urgency: urgency,
                now: now
            )
        }

        // 🔥 7. TARGET STAGE (NEW CORE LOGIC)
        let targetStage = stageFor(daysOverdue: daysOverdue)

        // 🔥 8. COOL DOWN (Client behavior layer)
        let daysSinceLast = calculateDaysSinceLastAction(invoice: invoice, now: now)
        let interval = invoice.clientType.escalationInterval

        let cooldownExpired =
            (invoice.lastEscalationSentAt == nil) ||
            (daysSinceLast >= interval)

        // 🔥 9. NEXT STAGE (Controlled progression)
        var nextRecommendedStage: EscalationStage? = nil
        var canEscalate = false

//        if cooldownExpired {
//
//            let nextRaw = currentStage.rawValue + 1
//
//            if let nextStage = EscalationStage(rawValue: nextRaw),
//               isEscalationStage(nextStage) {
//
//                // Prevent overshooting target
//                let allowedRaw = min(nextStage.rawValue, targetStage.rawValue)
//
//                if let finalStage = EscalationStage(rawValue: allowedRaw),
//                   finalStage.rawValue > currentStage.rawValue {
//
//                    nextRecommendedStage = finalStage
//                    canEscalate = true
//                }
//            }
//        }
        if cooldownExpired {

            let nextRaw = currentStage.rawValue + 1

            if let nextStage = EscalationStage(rawValue: nextRaw),
               isEscalationStage(nextStage),
               nextStage.rawValue > currentStage.rawValue {

                nextRecommendedStage = nextStage
                canEscalate = true
            }
        }

        return RecoveryState(
            id: invoice.id,
            currentStage: currentStage,
            nextRecommendedStage: nextRecommendedStage,
            daysOverdue: daysOverdue,
            urgency: urgency,
            recommendationReason: canEscalate
                ? "Escalation available. Moving toward \(targetStage.displayName)."
                : "Waiting for cooldown.",
            canEscalate: canEscalate,
            escalationExhausted: isFinalStage(currentStage),
            externalActionAvailable: false,
            nextAvailableDate: calculateNextAvailableDate(
                lastSentAt: invoice.lastEscalationSentAt,
                interval: interval
            ),
            status: canEscalate ? .actionRequired : .waiting
        )
    }

    // MARK: - 🔥 TARGET STAGE MAPPING (CORE)

    private func stageFor(daysOverdue: Int) -> EscalationStage {
        switch daysOverdue {
        case Int.min...0:
            return .awaitingPayment
        case 1...5:
            return .friendlyReminder
        case 6...13:
            return .firmReminder
        case 14...29:
            return .finalNotice
        default:
            return .formalDemandLetter
        }
    }

    // MARK: - Stage Guards

    private func isEscalationStage(_ stage: EscalationStage) -> Bool {
        switch stage {
        case .awaitingPayment,
             .friendlyReminder,
             .firmReminder,
             .finalNotice,
             .formalDemandLetter:
            return true
        default:
            return false
        }
    }

    private func isFinalStage(_ stage: EscalationStage) -> Bool {
        return stage == .formalDemandLetter
    }

    // MARK: - Pause Logic

    private func handlePauseLogic(invoice: Invoice, now: Date) -> RecoveryState {
        let isPromiseExpired =
            invoice.pauseReason == .clientRequestedExtension &&
            (invoice.pauseUntil != nil && now > invoice.pauseUntil!)

        let reason: String
        if invoice.pauseReason == .dispute {
            reason = "Paused: Payment is currently in dispute."
        } else if isPromiseExpired {
            reason = "Promise date reached. Ready to resume."
        } else {
            reason = "Paused until \(invoice.pauseUntil?.formatted(date: .abbreviated, time: .shortened) ?? "manual resume")."
        }

        return RecoveryState(
            id: invoice.id,
            currentStage: invoice.escalationStage,
            nextRecommendedStage: isPromiseExpired
                ? invoice.escalationStage.next
                : nil,
            daysOverdue: 0,
            urgency: .none,
            recommendationReason: reason,
            canEscalate: isPromiseExpired,
            escalationExhausted: false,
            externalActionAvailable: false,
            nextAvailableDate: invoice.pauseUntil,
            status: isPromiseExpired ? .actionRequired : .waiting
        )
    }

    // MARK: - Formal Demand

    private func handleFormalDemand(
        invoice: Invoice,
        daysOverdue: Int,
        urgency: RecoveryState.UrgencyLevel,
        now: Date
    ) -> RecoveryState {

        guard let sentAt = invoice.formalDemandSentAt else {
            return generateState(
                invoice: invoice,
                stage: .formalDemandLetter,
                status: .waiting,
                reason: "Awaiting sending of formal demand."
            )
        }

        let deadlinePassed: Bool
        let daysSinceDemand = Calendar.current.dateComponents([.day], from: sentAt, to: now).day ?? 0
        deadlinePassed = daysSinceDemand >= 7
    

        return RecoveryState(
            id: invoice.id,
            currentStage: .formalDemandLetter,
            nextRecommendedStage: deadlinePassed ? .externalAction : nil,
            daysOverdue: daysOverdue,
            urgency: urgency,
            recommendationReason: deadlinePassed
                ? "Legal deadline passed. Ready for external action."
                : "Waiting for 7-day legal deadline.",
            canEscalate: false,
            escalationExhausted: false,
            externalActionAvailable: deadlinePassed,
            nextAvailableDate: Calendar.current.date(byAdding: .day, value: 7, to: sentAt),
            status: deadlinePassed ? .externalReady : .waiting
        )
    }

    // MARK: - Utilities

    private func calculateDaysOverdue(invoice: Invoice, now: Date) -> Int {
        let calendar = Calendar.current
        let dueDate = calendar.startOfDay(for: invoice.dueDate)

        guard let graceDeadline = calendar.date(
            byAdding: .day,
            value: invoice.gracePeriod,
            to: dueDate
        ) else { return 0 }
        let today = calendar.startOfDay(for: now)
        guard today > graceDeadline else { return 0 }
        return calendar.dateComponents([.day], from: graceDeadline, to: today).day ?? 0
        
    }

    private func calculateDaysSinceLastAction(invoice: Invoice, now: Date) -> Int {
        guard let lastSent = invoice.lastEscalationSentAt else { return 999 }
        return Calendar.current.dateComponents([.day], from: lastSent, to: now).day ?? 0
        
    }

    private func calculateNextAvailableDate(lastSentAt: Date?, interval: Int) -> Date {
        guard let lastSent = lastSentAt else { return Date() }
        return Calendar.current.date(byAdding: .day, value: interval, to: lastSent) ?? Date()
        
    }
//    private func computeUrgency(
//        daysOverdue: Int,
//        clientType: Invoice.ClientType
//    ) -> RecoveryState.UrgencyLevel {
//
//        let base: RecoveryState.UrgencyLevel
//
//        if daysOverdue > 45 { base = .high }
//        else if daysOverdue > 14 { base = .medium }
//        else { base = .low }
//
//        if clientType == .paysOnTime && base == .high {
//            return .medium
//        }
//
//        return base
//    }
    private func computeUrgency(
        daysOverdue: Int,
        clientType: Invoice.ClientType
    ) -> RecoveryState.UrgencyLevel {

        let base: RecoveryState.UrgencyLevel

        switch daysOverdue {
        case Int.min...0:
            base = .none

        case 1...14:
            base = .low

        case 15...29:
            base = .medium

        default:
            base = .high
        }

        return base
    }

    private func generateState(
        invoice: Invoice,
        stage: EscalationStage,
        status: RecoveryState.RecoveryStatus,
        reason: String,
        exhausted: Bool = false
    ) -> RecoveryState {

        return RecoveryState(
            id: invoice.id,
            currentStage: stage,
            nextRecommendedStage: nil,
            daysOverdue: 0,
            urgency: .none,
            recommendationReason: reason,
            canEscalate: false,
            escalationExhausted: exhausted,
            externalActionAvailable: false,
            nextAvailableDate: nil,
            status: status
        )
    }
}

