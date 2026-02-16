//
//  EscalationLadderView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 14/02/26.
//

import SwiftUI
import SwiftData

struct EscalationLadderView: View {
    let currentStage: EscalationStage
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(EscalationStage.allCases, id: \.self) { stage in
                Text(stage.displayName)
                    .font(stage == currentStage ? .headline : .subheadline)
                    .foregroundColor(color(for: stage))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func color(for stage: EscalationStage) -> Color {
        if stage.rawValue < currentStage.rawValue {
            return .gray
        } else if stage == currentStage {
            return .primary
        } else {
            return .gray.opacity(0.5)
        }
    }
}
