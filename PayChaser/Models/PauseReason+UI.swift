//
//  PauseReason+UI.swift
//  PayChaser
//
//  Created by Prashant Bhat on 23/04/26.
//

extension Invoice.PauseReason {
    var displayText: String {
        switch self {
        case .clientRequestedExtension:
            return "Client requested  time to pay"
        case .dispute:
            return "Invoice is under dispute"
        case .manual:
            return "Escalation paused manually"
        case .internalHold:
            return "Internal hold on invoice"
        }
    }

    var shortLabel: String {
        switch self {
        case .clientRequestedExtension:
            return "Payment extension"
        case .dispute:
            return "Dispute"
        case .manual:
            return "Paused"
        case .internalHold:
            return "Internal hold"
        }
    }
}
