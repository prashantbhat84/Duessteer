//
//  EscalationDebugView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 19/02/26.
//

import SwiftUI

struct EscalationDebugView: View {
    
    @State private var selectedStage: EscalationStage = .awaitingPayment
    @State private var overdueDays: Int = 5
    @State private var isPaid: Bool = false
    @State private var lastEscalationDaysAgo: Int = 1
    @State private var deadlineOffsetDays: Int = 7
    @State private var includeDeadline: Bool = false
    
    @State private var result: RecoveryState?
  
    
    private let engine = RecoveryEngine()
    
    var body: some View {
        NavigationStack {
            Form {
                
                // MARK: Stage
                Section("Stage") {
                    Picker("Current Stage", selection: $selectedStage) {
                        ForEach(EscalationStage.allCases, id: \.self) { stage in
                            Text(stage.displayName).tag(stage)
                        }
                    }
                }
                
                // MARK: Overdue
                Section("Overdue") {
                    Stepper("Days Overdue: \(overdueDays)",
                            value: $overdueDays,
                            in: -5...60)
                }
                
                // MARK: Flags
                Section("Flags") {
                    Toggle("Mark as Paid", isOn: $isPaid)
                    
                    Stepper("Last Escalation Days Ago: \(lastEscalationDaysAgo)",
                            value: $lastEscalationDaysAgo,
                            in: 0...30)
                }
                
                // MARK: Formal Demand
                Section("Formal Demand Deadline") {
                    Toggle("Include Deadline", isOn: $includeDeadline)
                    
                    if includeDeadline {
                        Stepper("Deadline Offset Days: \(deadlineOffsetDays)",
                                value: $deadlineOffsetDays,
                                in: -10...30)
                    }
                }
                
                // MARK: Evaluate
                Button("Evaluate Engine") {
                    evaluate()
                   
                }
            }
            .navigationTitle("Escalation Debug")
        }
        .sheet(item: $result) { state in
            EscalationResultView(state: state)
        }

    }
    
    private func evaluate() {
        
        let invoice = Invoice.makeTestInvoice(
            stage: selectedStage,
            overdueDays: overdueDays,
            paid: isPaid,
            lastEscalationDaysAgo: lastEscalationDaysAgo,
            formalDeadlineDaysFromNow: includeDeadline ? deadlineOffsetDays : nil
        )
        
        result = engine.evaluate(invoice: invoice)
    }
}
