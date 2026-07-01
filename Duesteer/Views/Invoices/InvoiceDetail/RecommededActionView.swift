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
            Text(StaticContent.RecommendedAction.title)
                .font(.headline)

            Text(state.recommendationReason)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if state.canEscalate,
                let next = state.nextRecommendedStage
            {
                Button {
                    onEscalateTapped(next)
                } label: {
                    Text(StaticContent.RecommendedAction.escalateButton(nextStageDisplayName: next.displayName))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

            } else {
                Text(StaticContent.RecommendedAction.noActionRequired)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }

        .shadow(radius: 4)
    }
}
