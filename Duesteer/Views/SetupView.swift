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
    @State private var isLoading: Bool = false
    @State private var senderName: String = ""
    @State private var email: String = ""
  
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
                TextField(StaticContent.Setup.emailAddressPlaceholder, text: $email)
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
                            Text(StaticContent.Setup.pleaseWaitMessage)
                        }
                    } else {
                        Text(StaticContent.continueButton)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(!isValid || isLoading)
            }
            VStack(spacing: 2) {
                Text(StaticContent.Setup.agreementPrefix)
                    .foregroundStyle(.secondary)
                HStack(spacing: 4) {
                    if let termsURL = URL(string: appConfigViewModel.termsURL),
                        let privacyURL = URL(
                            string: appConfigViewModel.privacyPolicyURL
                        )
                    {
                        Link(StaticContent.Setup.termsOfService, destination: termsURL)
                        Text(StaticContent.Setup.agreementConjunction)
                            .foregroundStyle(.secondary)
                        Link(StaticContent.Setup.privacyPolicy, destination: privacyURL)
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
                        yearlyProductId: (configs.yearlyProductId),
                        freeInvoiceLimit: configs.freeInvoiceLimit,
                        monthlyPriceDisplay: configs.monthlyPriceDisplay,
                        monthlyPriceAmount: configs.monthlyPriceAmount,
                        yearlyPriceDisplay: configs.yearlyPriceDisplay,                        
                        yearlyPriceAmount: configs.yearlyPriceAmount,
                        yearlyMonthlyEquivalent: configs.yearlyMonthlyEquivalent
                    )
                    appConfigViewModel.load(config: appConfig)
                    // Use configs if needed
                } catch {
                    AnalyticsManager.shared.logError("Failed to fetch configs: \(error.localizedDescription)", attributes: [
                        StaticContent.InvoiceList.emailLabel : userViewModel.email
                    ])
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
            let attributes: [String: String] = [
                "message": "set up completed successfully",
                StaticContent.InvoiceList.emailLabel : email,
                "name": senderName,
                "screen": "setup_view",
                "$screen_name": "Set Up View"
            ]
            // Supabase sync
            let user = try await SupabaseManager.shared
                .createOrUpdateUser(
                    email: email,
                    name: senderName
                )
            userViewModel.updateName(user.name)
            userViewModel.updateEmail(user.email)
            userViewModel.updatePremium(user.isPremium)
            AnalyticsManager.shared.identifyUser(email: user.email)
            AnalyticsManager.shared.capture(.setupCompleted, screen: .setup, properties: attributes)

            appState.route = .invoices

        } catch {
            let attributes: [String: String] = [
                "error": String(describing: error),
                "localizedDescription": error.localizedDescription,
                StaticContent.InvoiceList.emailLabel: email,
                "name": senderName
            ]
            AnalyticsManager.shared.logError("User creation failed", attributes: attributes)
        }
    }
}

