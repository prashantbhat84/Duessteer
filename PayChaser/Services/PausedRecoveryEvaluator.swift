//
//  PausedRecoveryEvaluator.swift
//  PayChaser
//
//  Created by Prashant Bhat on 22/03/26.
//

//
//  PausedRecoveryEvaluator.swift
//  PayChaser
//
//  Created by Prashant Bhat on 19/03/26.
//
import Foundation

struct PausedRecoveryEvaluator {
    private let engine = RecoveryEngine()

    func evaluate(invoice: Invoice, now: Date = Date(), overrideUnits: Int? = nil) -> RecoveryState {
        // 1. Get base truth
        let base = engine.evaluate(invoice: invoice, now: now, overrideUnits: overrideUnits)

        // 2. Apply pause override
        guard invoice.isPaused else {
            return base
        }

        // 3. Check if pause expired
        if let pauseUntil = invoice.pauseUntil, now >= pauseUntil {
            return base // auto-resume
        }

        // 4. Override ONLY actionability (NOT state logic)
        return RecoveryState(
            id: base.id,
            currentStage: base.currentStage,
            nextRecommendedStage: nil, //  block escalation
            daysOverdue: base.daysOverdue,
            urgency: base.urgency,
            recommendationReason: pauseMessage(invoice: invoice),
            canEscalate: false,
            escalationExhausted: base.escalationExhausted,
            externalActionAvailable: false,
            nextAvailableDate: nil,
            //  block legal escalation too
//            recommendedMessage: pauseMessage(invoice: invoice),
            templateKey: nil, // block messaging templates
            status: .waiting // key: force waiting
        )
    }

    private func pauseMessage(invoice: Invoice) -> String {
        if let until = invoice.pauseUntil {
            return "Paused until \(until.formatted(date: .abbreviated, time: .omitted))"
        }
        return "Escalation paused"
    }
}
