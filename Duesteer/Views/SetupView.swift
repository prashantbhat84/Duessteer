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
    //    @Environment(\.modelContext) private var context
    @State private var isLoading: Bool = false

    @State private var senderName: String = ""
    @State private var email: String = ""
//    @State private var userViewModel = UserViewModel()
    @Environment(UserViewModel.self)
    private var userViewModel
    @Environment(AppConfigViewModel.self)
    private var appConfigViewModel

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

            VStack(spacing: 8) {
                Text(StaticContent.mainMessage)
                    .font(.system(size: 30, weight: .bold))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .center, spacing: 4) {
                    Text(StaticContent.secondaryMessage)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)

                }

            }

            // MARK: - Input

            VStack(spacing: 16) {
                TextField(StaticContent.placeHolderContent, text: $senderName)
                    .textFieldStyle(.roundedBorder)
                TextField("Email Address", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                Button {
                    Task {
                        await saveAndProceed()
                    }
                } label: {

                    if isLoading {
                        HStack {
                            ProgressView()
                            Text("Please wait...")
                        }
                    } else {
                        Text(StaticContent.continueButton)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(!isValid || isLoading)
            }
            VStack(spacing: 2) {
                Text("By continuing, you agree to our")
                    .foregroundStyle(.secondary)
                HStack(spacing: 4) {
                    if let termsURL = URL(string: appConfigViewModel.termsURL),
                        let privacyURL = URL(
                            string: appConfigViewModel.privacyPolicyURL
                        )
                    {
                        Link("Terms of Service", destination: termsURL)
                        Text("and")
                            .foregroundStyle(.secondary)
                        Link("Privacy Policy", destination: privacyURL)
                    }
                }
            }
            .font(.caption)

            .multilineTextAlignment(.center)

            Spacer()
        }
        .padding()
        .onAppear {
            Task {
                do {
                    let configs = try await SupabaseManager.shared.getConfig()
                    print("configs")
                    print(configs.privacyPolicyURL)
                    print(configs.termsURL)
                    print(configs.supportEmail)
                    if configs.privacyPolicyURL.isEmpty
                        || configs.termsURL.isEmpty
                        || configs.supportEmail.isEmpty
                    {
                        return
                    }
                    let appConfig = AppConfig(
                        privacyPolicyURL: configs.privacyPolicyURL,
                        termsURL: configs.termsURL,
                        supportEmail: configs.supportEmail,
                        paywallHeadline: (configs.paywallHeadline),
                        paywallSubheadline: (configs.paywallSubheadline),
                        recommendedPlan: (configs.recommendedPlan),
                        yearlyBadgeText: (configs.yearlyBadgeText),
                        monthlyProductId: (configs.monthlyProductId),
                        yearlyProductId: (configs.yearlyProductId)
                    )
                    appConfigViewModel.load(config: appConfig)
                    // Use configs if needed
                } catch {
                    print("Failed to fetch configs:", error)
                }
            }
        }

    }
    func saveAndProceed() async {
        isLoading = true
        defer {
            isLoading = false
        }
        do {

            // Supabase sync
            let user = try await SupabaseManager.shared
                .createOrUpdateUser(
                    email: email,
                    name: senderName
                )
            userViewModel.updateName(user.name)
            userViewModel.updateEmail(user.email)
            userViewModel.updatePremium(user.isPremium)

            appState.route = .invoices

        } catch {
            print("error")
            print(error)
            print("Failed saving user:")
        }
    }
}

