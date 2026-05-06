//
//  SetupView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 16/02/26.
//

import SwiftData
import SwiftUI

struct SetupView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var context

    @State private var senderName: String = ""
    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // MARK: - Brand Logo Placeholder

            VStack(spacing: 8) {
                Image(systemName: "arrow.up.right.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
                    .foregroundStyle(.black)

                Text(StaticContent.title)
                    .font(.title2)
                    .fontWeight(.semibold)
            }

            Spacer()

            // MARK: - Headline

            VStack(spacing: 12) {
                Text(StaticContent.mainMessage)
                    .font(.system(size: 30, weight: .bold))
                    .multilineTextAlignment(.center)

                Text(StaticContent.secondaryMessage)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            // MARK: - Input

            VStack(spacing: 16) {
                TextField(StaticContent.placeHolderContent, text: $senderName)
                    .textFieldStyle(.roundedBorder)

                Button(StaticContent.continueButton) {
                    saveAndProceed()
                }
                .buttonStyle(.borderedProminent)
                .disabled(senderName.trimmingCharacters(in: .whitespaces).isEmpty)
            }

            Spacer()
        }
        .padding()
        
  
    }
    func getUser()-> String {
        let settings = UserSettingsStore.shared
            .getOrCreate(context: context)

        let senderName = settings.senderName
        return senderName
    }
    func saveAndProceed() {
        
print("SAVE CONTEXT",context)
        do {

            try UserSettingsStore.shared
                .updateSenderName(
                    senderName,
                    context: context
                )

            appState.route = .invoices

        } catch {

            print("Failed saving sender name:", error)
        }
    }
}
