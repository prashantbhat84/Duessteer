//
//  RecommededActionView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 15/02/26.
//

import SwiftUI

struct RecommendedActionView: View {
    
    let state: RecoveryState
    let onEscalateTapped: (EscalationStage) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            Text("Recommended Action")
                .font(.headline)
            
            Text(state.recommendationReason)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            if state.canEscalate,
               let next = state.nextRecommendedStage {
                
                Button {
                    onEscalateTapped(next)
                } label: {
                    Text("Escalate to \(next.displayName)")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                
            } else {
                Text("No action required at this time.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        
        .shadow(radius: 4)
    }
}

