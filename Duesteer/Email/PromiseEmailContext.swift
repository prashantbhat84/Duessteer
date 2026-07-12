//
//  PromiseEmailContext.swift
//  Duesteer
//
//  Created by Prashant Bhat on 12/07/26.
//


import Foundation

enum PromiseEmailFrequency {
    case first
    case repeated
}

enum PromiseEmailScenario {
    case ordinary
    case afterResolvedDispute
}

struct PromiseEmailContext {
    let scenario: PromiseEmailScenario
    let frequency: PromiseEmailFrequency
    let disputeFrequency: PromiseEmailFrequency
    let promisedDate: Date

    var hasRepeatedBehaviour: Bool {
        frequency == .repeated ||
        disputeFrequency == .repeated
    }

    init?(
        invoice: Invoice,
        stage: EscalationStage
    ) {
        // Friendly Reminder must always remain normal.
        switch stage {
        case .firmReminder,
             .finalNotice,
             .formalDemandLetter:
            break

        default:
            return nil
        }

        guard invoice.hasBrokenPromise,
              let promisedDate = invoice.promisedPaymentDate
        else {
            return nil
        }

        self.promisedDate = promisedDate

        self.scenario = invoice.isBrokenPromiseAfterResolvedDispute
            ? .afterResolvedDispute
            : .ordinary

        // An active broken promise with a zero counter is treated as
        // the first occurrence for migration/backward compatibility.
        self.frequency = invoice.brokenPromiseCount >= 2
            ? .repeated
            : .first

        self.disputeFrequency = invoice.disputeCount >= 2
            ? .repeated
            : .first
    }
}
