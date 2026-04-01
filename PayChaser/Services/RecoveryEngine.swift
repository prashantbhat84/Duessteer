import Foundation

struct RecoveryEngine {
    func evaluate(invoice: Invoice, now: Date = Date(), overrideUnits: Int? = nil) -> RecoveryState {
        let clientType = invoice.clientType

        let isTestMode = overrideUnits != nil
        let effectiveDaysOverdue: Int

        if let override = overrideUnits {
            effectiveDaysOverdue = override
        } else {
            effectiveDaysOverdue = calculateDaysOverdue(invoice: invoice, now: now)
        }

        let currentStage = invoice.escalationStage

        // MARK: - Rule 6: Paid Protection

        if invoice.paidAt != nil {
            return RecoveryState(
                id: invoice.id,
                currentStage: currentStage,
                nextRecommendedStage: nil,
                daysOverdue: 0,
                urgency: .none,
                recommendationReason: "Invoice marked as paid.",
                canEscalate: false,
                escalationExhausted: true,
                externalActionAvailable: false,
//                recommendedMessage: "Invoice is paid. No action needed.",
                templateKey: templateKeyFor(stage: .paid, urgency: .low),
                status: .completed
            )
        }

        // MARK: - Rule 7: Early Bird Protection

        if effectiveDaysOverdue <= 0 {
            return RecoveryState(
                id: invoice.id,
                currentStage: currentStage,
                nextRecommendedStage: nil,
                daysOverdue: 0,
                urgency: .none,
                recommendationReason: "Invoice not yet overdue.",
                canEscalate: false,
                escalationExhausted: false,
                externalActionAvailable: false,
//                recommendedMessage: "Invoice is not overdue. No action needed.",
                templateKey: templateKeyFor(stage: .awaitingPayment, urgency: .low),
                status: .waiting
            )
        }

        let urgency = computeUrgency(daysOverdue: effectiveDaysOverdue, clientType: clientType)

        // MARK: - Rule 13: Formal Demand Handling

        if currentStage == .formalDemandLetter {
            return handleFormalDemand(invoice: invoice, daysOverdue: effectiveDaysOverdue, urgency: urgency, now: now, isTestMode: isTestMode)
        }

        // MARK: - Rule 8: Target Stage

        let targetStage = stageFor(daysOverdue: effectiveDaysOverdue, clientType: clientType)

        // MARK: - Rule 9 & 10: Logic Protection

        if targetStage.rawValue <= currentStage.rawValue {
            return RecoveryState(id: invoice.id,
                                 currentStage: currentStage,
                                 nextRecommendedStage: nil,
                                 daysOverdue: effectiveDaysOverdue,
                                 urgency: urgency,
                                 recommendationReason: "Current stage appropriate.",
                                 canEscalate: false, escalationExhausted: false, externalActionAvailable: false,
//                                  recommendedMessage: "Hold steady — current stage is appropriate.",
                                 templateKey: templateKeyFor(stage: currentStage, urgency: .low), status: .waiting)
        }

        let nextStageRaw = min(currentStage.rawValue + 1, targetStage.rawValue)
        guard let nextStage = EscalationStage(rawValue: nextStageRaw) else {
            return fallbackState(invoice: invoice, currentStage: currentStage, daysOverdue: effectiveDaysOverdue, urgency: urgency)
        }

        // MARK: - Rule 11: Cooldown (1 Day or 1 Minute)

        let coolingDown = isCoolingDown(invoice: invoice, now: now, isTestMode: isTestMode)
//        let message = messageFor(stage: nextStage, clientType: clientType)

        return RecoveryState(
            id: invoice.id,
            currentStage: currentStage,
            nextRecommendedStage: nextStage,
            daysOverdue: effectiveDaysOverdue,
            urgency: urgency,
            recommendationReason: "Escalation recommended.",
            canEscalate: !coolingDown,
            escalationExhausted: false,
            externalActionAvailable: false,
//            recommendedMessage: message,
            templateKey: templateKeyFor(stage: nextStage, urgency: urgency),
            status: coolingDown ? .waiting : .actionRequired
        )
    }

    private func calculateDaysOverdue(invoice: Invoice, now: Date) -> Int {
        let calendar = Calendar.current

        let dueDate = calendar.startOfDay(for: invoice.dueDate)
        let today = calendar.startOfDay(for: now)

        guard let graceDeadline = calendar.date(byAdding: .day, value: invoice.gracePeriod, to: dueDate),
              today > graceDeadline
        else {
            return 0
        }

        return calendar.dateComponents([.day], from: graceDeadline, to: today).day ?? 0
    }

    private func isCoolingDown(invoice: Invoice, now: Date, isTestMode: Bool) -> Bool {
        guard let lastSent = invoice.lastEscalationSentAt else { return false }
        return isTestMode ? (now.timeIntervalSince(lastSent) < 60) : Calendar.current.isDate(lastSent, inSameDayAs: now)
    }

    ///    private func stageFor(daysOverdue: Int) -> EscalationStage {
    ///        if daysOverdue >= 30 { return .formalDemandLetter }
    ///        if daysOverdue >= 15 { return .finalNotice }
    ///        if daysOverdue >= 8 { return .firmReminder }
    ///        return .friendlyReminder
    ///    }
    private func stageFor(daysOverdue: Int, clientType: Invoice.ClientType) -> EscalationStage {
        let interval = clientType.escalationInterval

        if daysOverdue >= interval * 4 { return .formalDemandLetter }
        if daysOverdue >= interval * 2 { return .finalNotice }
        if daysOverdue >= interval { return .firmReminder }
        return .friendlyReminder
    }

    ///    private func computeUrgency(daysOverdue: Int) -> RecoveryState.UrgencyLevel {
    ///        if daysOverdue > 30 { return .high }
    ///        if daysOverdue > 7 { return .medium }
    ///        return .low
    ///    }
    ///    private func computeUrgency(daysOverdue: Int, clientType:Invoice.ClientType) -> RecoveryState.UrgencyLevel {
    ///
    ///        let adjusted = daysOverdue + urgencyBoost(for: clientType)
    ///
    ///        if adjusted > 30 { return .high }
    ///        if adjusted > 7 { return .medium }
    ///        return .low
    ///    }
    ///    private func urgencyBoost(for clientType: Invoice.ClientType) -> Int {
    ///        switch clientType {
    ///        case .paysLate, .hardToReach:
    ///            return 5
    ///        case .paysOnTime:
    ///            return -3
    ///        default:
    ///            return 0
    ///        }
    ///    }
    private func maxUrgency(
        for clientType: Invoice.ClientType
    ) -> RecoveryState.UrgencyLevel {
        switch clientType {
        case .paysOnTime:
            return .medium // NEVER go aggressive

        case .newClient:
            return .high // unknown risk

        case .paysLate:
            return .high // needs pressure

        case .hardToReach:
            return .high // needs pressure
        }
    }

    private func computeUrgency(
        daysOverdue: Int,
        clientType: Invoice.ClientType
    ) -> RecoveryState.UrgencyLevel {
        let baseUrgency: RecoveryState.UrgencyLevel

        if daysOverdue > 30 {
            baseUrgency = .high
        } else if daysOverdue > 7 {
            baseUrgency = .medium
        } else {
            baseUrgency = .low
        }

        return min(baseUrgency, maxUrgency(for: clientType))
    }

    private func handleFormalDemand(invoice: Invoice, daysOverdue: Int, urgency: RecoveryState.UrgencyLevel, now: Date, isTestMode: Bool) -> RecoveryState {
        guard let sentAt = invoice.formalDemandSentAt else {
            return fallbackState(invoice: invoice, currentStage: .formalDemandLetter, daysOverdue: daysOverdue, urgency: urgency)
        }

        let simulatedDaysSinceDemand: Int

        if isTestMode {
            // 🔥 KEY FIX: simulate deadline using override units
            // Assume formal demand was sent at stage transition
            simulatedDaysSinceDemand = max(0, daysOverdue - 30) // since formal demand starts at 30
        } else {
            simulatedDaysSinceDemand = Calendar.current.dateComponents(
                [.day],
                from: sentAt,
                to: now
            ).day ?? 0
        }
        let passed = simulatedDaysSinceDemand >= 7
        return RecoveryState(
            id: invoice.id,
            currentStage: .formalDemandLetter,
            nextRecommendedStage: passed ? .externalAction : nil,
            daysOverdue: daysOverdue,
            urgency: urgency,
            recommendationReason: passed
                ? "No response after formal demand. Consider external recovery."
                : "Awaiting response to formal demand.",
            canEscalate: false,
            escalationExhausted: false,
            externalActionAvailable: passed,
//            recommendedMessage: passed ? "No response after formal demand. Consider engaging external recovery." : "Formal demand sent. Awaiting response for up to 7 days.",
            templateKey: passed ? templateKeyFor(stage: .externalAction, urgency: urgency) : templateKeyFor(stage: .formalDemandLetter, urgency: urgency),
            status: passed ? .externalReady : .waiting
        )
    }

    private func fallbackState(invoice: Invoice, currentStage: EscalationStage, daysOverdue: Int, urgency: RecoveryState.UrgencyLevel) -> RecoveryState {
        return RecoveryState(id: invoice.id, currentStage: currentStage, nextRecommendedStage: nil, daysOverdue: daysOverdue, urgency: urgency, recommendationReason: "No action.", canEscalate: false, escalationExhausted: false, externalActionAvailable: false,
//            recommendedMessage: "No immediate action recommended.",
                             templateKey: templateKeyFor(stage: currentStage, urgency: urgency),
                             status: .waiting)
    }
//    private func messageFor(stage: EscalationStage, clientType: Invoice.ClientType) -> String {
//
    ////        switch stage {
    ////
    ////        case .friendlyReminder:
    ////            switch clientType {
    ////                case .paysOnTime:
    ////                    return "Hey — just checking if this slipped through."
    ////                case .hardToReach:
    ////                    return "Hi — following up as I haven’t heard back on this invoice."
    ////                case .newClient:
    ////                     return "Hey just checking on this invoice. Please let me know if anything is required from my side"
    ////                case .paysLate:
    ////                    return "Hey - Just a quick reminder on this invoice.Would appreciate an updateon when can I expect the payment"
    ////                default:
    ////                    return "Just checking in on this invoice. Let me know if there is an update"
    ////            }
    ////        case .firmReminder:
    ////            switch clientType {
    ////                case .paysOnTime:
    ////                    return "Hey — just checking if this slipped through."
    ////                case .hardToReach:
    ////                    return "Hi — following up as I haven’t heard back on this invoice."
    ////                case .newClient:
    ////                     return "Hey just checking on this invoice. Please let me know if anything is required from my side"
    ////                case .paysLate:
    ////                    return "Hey - Just a quick reminder on this invoice.Would appreciate an updateon when can I expect the payment"
    ////                default:
    ////                    return "Just checking in on this invoice. Let me know if there is an update"
    ////            }
    ////        case .finalNotice:
    ////            switch clientType {
    ////                case .paysOnTime:
    ////                    return "Hey — just checking if this slipped through."
    ////                case .hardToReach:
    ////                    return "Hi — following up as I haven’t heard back on this invoice."
    ////                case .newClient:
    ////                     return "Hey just checking on this invoice. Please let me know if anything is required from my side"
    ////                case .paysLate:
    ////                    return "Hey - Just a quick reminder on this invoice.Would appreciate an updateon when can I expect the payment"
    ////                default:
    ////                    return "Just checking in on this invoice. Let me know if there is an update"
    ////            }
    ////        case .formalDemandLetter:
    ////            switch clientType {
    ////                    case .paysOnTime:
    ////                        return "Hey — just checking if this slipped through."
    ////                    case .hardToReach:
    ////                        return "Hi — following up as I haven’t heard back on this invoice."
    ////                    case .newClient:
    ////                         return "Hey just checking on this invoice. Please let me know if anything is required from my side"
    ////                    case .paysLate:
    ////                        return "Hey - Just a quick reminder on this invoice.Would appreciate an updateon when can I expect the payment"
    ////                    default:
    ////                        return "Just checking in on this invoice. Let me know if there is an update"
    ////            }
    ////
    ////        default:
    ////            return "Final reminder regarding outstanding invoice."
    ////        }
//    }
}
