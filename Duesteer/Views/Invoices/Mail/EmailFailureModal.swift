//
//  EmailFailureModal.swift
//  PayChaser
//
//  Created by Prashant Bhat on 06/04/26.
//

import SwiftUI

struct EmailFailureModal: View {
    var onRetry: () -> Void
    var onUseCopy: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            // Icon
            Image(systemName: StaticContent.EmailFailureModal.icon)
                .font(.system(size: 50))
                .foregroundColor(.red)
                .padding(.top, 20)

            // Text Content
            VStack(spacing: 8) {
                Text(StaticContent.EmailFailureModal.title)
                    .font(.headline)
                    .multilineTextAlignment(.center)

                Text(
                    StaticContent.EmailFailureModal.message
                )
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
            }

            // Action Buttons
            VStack(spacing: 12) {
                Button(action: onRetry) {
                    Text(StaticContent.EmailFailureModal.tryAgainButton)
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.black)
                        .cornerRadius(10)
                }

                Button(action: onUseCopy) {
                    Text(StaticContent.EmailFailureModal.copyAndSendButton)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(UIColor.systemGray6))
                        .cornerRadius(10)
                }

                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.top, 4)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
        .padding()
        .background(Color(UIColor.systemBackground))
        .cornerRadius(20)
        .shadow(radius: 10)
    }
}
