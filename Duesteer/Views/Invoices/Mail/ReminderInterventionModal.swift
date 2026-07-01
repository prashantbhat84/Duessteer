//
//  ReminderInterventionModal.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/04/26.
//

import SwiftUI

struct ReminderInterventionModal: View {
    let invoiceAmount: String
    var onContinue: () -> Void
    var onSkip: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            // Icon Header (matches the red shield style)
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.yellow.opacity(0.15))  // Softer yellow background
                    .frame(width: 56, height: 56)

                Image(systemName: StaticContent.ReminderInterventionModal.icon)
                    .foregroundColor(.orange)  // Neutral warning color
                    .font(.system(size: 28))
            }
            .padding(.top, 8)

            // Text Content
            VStack(spacing: 10) {
                Text(StaticContent.ReminderInterventionModal.title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)

                Text(
                    StaticContent.ReminderInterventionModal.message(invoiceAmount: invoiceAmount)
                )
                .font(.system(size: 16))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 4)
            }

            // Action Buttons
            VStack(spacing: 12) {
                // Primary CTA: Blue
                Button(action: onContinue) {
                    Text(StaticContent.ReminderInterventionModal.primaryButton)
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }

                // Secondary CTA: Gray/Secondary
                Button(action: onSkip) {
                    Text(StaticContent.ReminderInterventionModal.secondaryButton)
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color(.systemGray6))
                        .foregroundColor(.primary)
                        .cornerRadius(12)
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(UIColor.systemBackground))
        )
        .shadow(color: Color.black.opacity(0.15), radius: 20, x: 0, y: 10)
        .padding(.horizontal, 30)  // Margin from screen edges
    }
}
