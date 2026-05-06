//
//  EscalationViewModel.swift
//  PayChaser
//
//  Created by Prashant Bhat on 10/03/26.
//

import Foundation
import SwiftData
import SwiftUI
import Combine

@MainActor
final class EscalationViewModel: ObservableObject {
    var objectWillChange: ObservableObjectPublisher
    
    private let engine = RecoveryEngine()
   
    
    // The state the View watches
    @Published var recoveryState: RecoveryState?
    @Published var invoice: Invoice
 

    // MARK: - Testing Controls

    // Using a Compiler Flag ensures this doesn't accidentally ship to customers
    #if DEBUG

        var isTestMode: Bool = true // Set to false to see real-world behavior
    #else
        private let isTestMode: Bool = false
    #endif

    init(invoice: Invoice) {
        self.invoice = invoice
       
        self.objectWillChange = .init()
        refreshState()
    }
   
    
    
    // build email
    func buildEmail(
        context: ModelContext
    ) -> EmailContent? {
        print("CONTEXT", context)
        guard let recoveryState else { return nil }
        let settings = UserSettingsStore.shared
            .getOrCreate(context: context)

        let senderName = settings.senderName
        print("sender name", senderName)
        return PayChaser.buildEmail(
            state: recoveryState,
            invoice: invoice,
            senderName: senderName
        )
    }

    /// Re-evaluates the invoice based on the current date and engine rules
    func refreshState() {
        #if DEBUG

            if isTestMode {
                // Calculate minutes since due date to use as "days"
                let units = Int(Date().timeIntervalSince(invoice.dueDate) / 60)

                recoveryState = engine.evaluate(
                    invoice: invoice,
                    overrideUnits: units
                )
                return
            }
        #endif

        // Normal Production Path
        recoveryState = engine.evaluate(invoice: invoice)
    }

   

    /// Add the 'onComplete' parameter here
    func performEscalation(
        context: ModelContext,
        onComplete: @escaping () -> Void
    ) {
        guard let nextStage = recoveryState?.nextRecommendedStage else {
            return
        }
        // 1. Logic
        invoice.advanceEscalation(to: nextStage)

        // 2. Save
        try? context.save()

        // 3. Refresh internal state
        refreshState()

        // 4. Call the closure to trigger the dismissal in the view
        onComplete()
    }
}

