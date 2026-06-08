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
    @State private var email: String = ""

    var isValid: Bool {
        !senderName.trimmingCharacters(in: .whitespaces).isEmpty
            && email.contains("@")
    }
    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // MARK: - Brand Logo Placeholder

            VStack(spacing: 8) {
                Image("BrandLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 90)

                Text(StaticContent.title)
                    .font(.title2)
                    .fontWeight(.semibold)
            }

            Spacer()

            // MARK: - Headline

            VStack(spacing: 2) {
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
                TextField("Email Address", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                Button(StaticContent.continueButton) {
                    saveAndProceed()
                }
                .buttonStyle(.borderedProminent)
                .disabled(!isValid)
            }

            Spacer()
        }
        .padding()

    }
    func getUser() -> String {
        let settings = UserSettingsStore.shared
            .getOrCreate(context: context)

        guard let senderName = settings?.senderName else { return "" }
        return senderName
    }
    func saveAndProceed() {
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
