//
//  PauseEscalationView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 22/03/26.
//
import SwiftUI

struct PauseEscalationView: View {
    @Binding var isPresented: Bool
    let invoice: Invoice

    var body: some View {
        VStack(spacing: 20) {
            Text("Why are you pausing escalation?")
                .font(.headline)

            Text("Are you sure you want to do this?")
                .font(.subheadline)
                .multilineTextAlignment(.center)

            HStack {
                Button("Cancel") {
                    withAnimation { isPresented = false }
                }
                .buttonStyle(.bordered)

                Button("Confirm") {
                    // Do logic here
                    withAnimation { isPresented = false }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(width: 280) // Standard "Dialog" width
        .background(RoundedRectangle(cornerRadius: 20)
            .fill(Color(UIColor.systemBackground))
            .shadow(radius: 10))
    }
}
