//
//  EscalationViewModel.swift
//  PayChaser
//
//  Created by Prashant Bhat on 10/03/26.
//

//import Foundation
//
//@Observable
//class EscalationViewModel {
//    private let engine = RecoveryEngine()
//
//    // This is the state the View will watch
//    var recoveryState: RecoveryState?
//    var invoice: Invoice
//
//
//    init(invoice: Invoice) {
//        self.invoice = invoice
//        self.refreshState()
//    }
//
//    func refreshState() {
//        // Call your engine's evaluate function
//        self.recoveryState = engine.evaluate(invoice: invoice)
//    }
//
//    // Call this when a button is pressed to update the invoice and the UI
//    func performEscalation() {
//        // 1. Logic to update the invoice stage (e.g., API call or DB update)
//        // 2. Refresh the local state
//        refreshState()
//    }
//}

//FOR TESTING
import Foundation
import Observation
import SwiftData

@Observable
class EscalationViewModel {
    private let engine = RecoveryEngine()

    // The state the View watches
    var recoveryState: RecoveryState?
    var invoice: Invoice

    // MARK: - Testing Controls
    // Using a Compiler Flag ensures this doesn't accidentally ship to customers
    #if DEBUG
    
        var isTestMode: Bool = true  // Set to false to see real-world behavior
    #else
        private let isTestMode: Bool = false
    #endif

    init(invoice: Invoice) {
        self.invoice = invoice
        self.refreshState()
    }

    /// Re-evaluates the invoice based on the current date and engine rules
    func refreshState() {
        #if DEBUG
        
            if isTestMode {
               
                // Calculate minutes since due date to use as "days"
                let units = Int(Date().timeIntervalSince(invoice.dueDate) / 60)
                
                self.recoveryState = engine.evaluate(
                    invoice: invoice,
                    overrideUnits: units
                )
                return
            }
        #endif

        // Normal Production Path
        self.recoveryState = engine.evaluate(invoice: invoice)
    }
    func generateMessagePreview(for stage: EscalationStage, invoice: Invoice) -> String {
        switch stage {
        case .friendlyReminder:
            return "Hi \(invoice.clientName), just a reminder that invoice \(invoice.invoiceNumber) is overdue."
            
        case .firmReminder:
            return "Hi \(invoice.clientName), this is a reminder that invoice \(invoice.invoiceNumber) remains unpaid."
            
        case .finalNotice:
            return "Final notice: Invoice \(invoice.invoiceNumber) is still outstanding. Please settle immediately."
            
        case .formalDemandLetter:
            return "Formal demand: Payment for invoice \(invoice.invoiceNumber) is required within 7 days."
            
        case .externalAction:
            return "Escalating invoice \(invoice.invoiceNumber) to external recovery action."
            
        default:
            return ""
        }
    }

    // Add the 'onComplete' parameter here
    func performEscalation(
        context: ModelContext,
        onComplete: @escaping () -> Void
    ) {
        guard let nextStage = recoveryState?.nextRecommendedStage else {
            return
        }
        let messagePreview = generateMessagePreview(for: nextStage, invoice: invoice)
        // 1. Logic
        invoice.advanceEscalation(to: nextStage, messagePreview: messagePreview)

        // 2. Save
        try? context.save()

        // 3. Refresh internal state
        refreshState()

        // 4. Call the closure to trigger the dismissal in the view
        onComplete()
    }
}
