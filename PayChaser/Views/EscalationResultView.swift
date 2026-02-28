//
//  EscalationResultView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 19/02/26.
//
import SwiftUI

struct EscalationResultView: View {
    
    let state: RecoveryState
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    resultRow("Current Stage",
                              state.currentStage.displayName)
                    
                    resultRow("Next Recommended",
                              state.nextRecommendedStage?.displayName ?? "None")
                    
                    resultRow("Days Overdue",
                              "\(state.daysOverdue)")
                    
                    resultRow("Urgency",
                              String(describing: state.urgency))
                    
                    resultRow("Can Escalate",
                              state.canEscalate.description)
                    
                    resultRow("Escalation Exhausted",
                              state.escalationExhausted.description)
                    
                    resultRow("External Action Available",
                              state.externalActionAvailable.description)
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Recommendation Reason")
                            .font(.headline)
                        
                        Text(state.recommendationReason)
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding()
            }
            .navigationTitle("Engine Result")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func resultRow(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Text(value)
                .font(.headline)
        }
    }
}


