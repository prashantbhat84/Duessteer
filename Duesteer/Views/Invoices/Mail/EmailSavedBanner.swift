//
//  EmailSavedBanner.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/04/26.
//
import SwiftUI

struct EmailSavedBanner: View {
    var onSendNow: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            // 1. Icon
            Image(systemName: StaticContent.EmailSavedBanner.icon)
                .foregroundColor(.orange)
                .font(.system(size: 20))

            // 2. Text Container
            VStack(alignment: .leading, spacing: 2) {
                Text(StaticContent.EmailSavedBanner.title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.primary)

                Text(StaticContent.EmailSavedBanner.subtitle)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
                    .lineLimit(3)  // Allow multiple lines
                    .multilineTextAlignment(.leading)
                    // THIS TELLS SWIFTUI: Don't grow horizontally, grow vertically
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)  // Take up remaining space

            // 3. Action Button
            Button(action: onSendNow) {
                Text(StaticContent.EmailSavedBanner.sendNowButton)
                    .font(.system(size: 14, weight: .bold))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.yellow.opacity(0.8))
                    .foregroundColor(Color(white: 0.1))
                    .cornerRadius(10)
            }
            .layoutPriority(1)  // ENSURES the button gets its space first
            .fixedSize()  // Prevents the button from being squeezed
        }
        .padding(16)
        .background(Color.yellow.opacity(0.12))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}
