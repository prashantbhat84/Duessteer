//
//  ConfirmEmailSentAction.swift
//  PayChaser
//
//  Created by Prashant Bhat on 31/03/26.
//
import SwiftUI

struct ConfirmEmailSentActionView: View {
    var onMarkAsSent: () -> Void
    var onCancel: () -> Void

    @Environment(\.dismiss) var dismissSheet

    var body: some View {
        VStack(spacing: 24) {
            // Title
            Text(StaticContent.ConfirmEmailSentAction.title)
                .font(.system(size: 20, weight: .bold))
                .padding(.top, 35)

            VStack(spacing: 12) {
                // Primary Action
                Button(action: {
                    onMarkAsSent()
                    dismissSheet()
                }) {
                    Text(StaticContent.ConfirmEmailSentAction.markAsSentButton)
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.black)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }

                // Secondary Action
                Button(action: {
                    onCancel()

                }) {
                    Text(StaticContent.ConfirmEmailSentAction.notNowButton)
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(UIColor.systemGray6))
                        .foregroundColor(.primary)
                        .cornerRadius(12)
                }
            }
            .padding(.horizontal, 24)

            Spacer()
        }
        .background(Color.white)
    }
}

#Preview {
    // Testing the 35% detent look
    Text("Background View")
        .sheet(isPresented: .constant(true)) {
            ConfirmEmailSentActionView(onMarkAsSent: {}, onCancel: {})
                .presentationDetents([.fraction(0.35)])
        }
}
