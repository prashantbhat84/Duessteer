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

    private var trimmedName: String {
        senderName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isEmailValid: Bool {
        let email = trimmedEmail

        // Email must not contain whitespace.
        guard !email.contains(where: { $0.isWhitespace }) else {
            return false
        }

        let parts = email.split(
            separator: "@",
            omittingEmptySubsequences: false
        )

        // Exactly one @, with content on both sides.
        guard parts.count == 2,
              !parts[0].isEmpty,
              !parts[1].isEmpty
        else {
            return false
        }

        let domainParts = parts[1].split(
            separator: ".",
            omittingEmptySubsequences: false
        )

        // Domain must contain at least one dot.
        guard domainParts.count >= 2,
              domainParts.allSatisfy({ !$0.isEmpty })
        else {
            return false
        }

        // Require at least 2 characters after the final dot.
        guard let topLevelDomain = domainParts.last,
              topLevelDomain.count >= 2
        else {
            return false
        }

        return true
    }

    private var shouldShowEmailError: Bool {
        !trimmedEmail.isEmpty && !isEmailValid
    }

    private var isFormValid: Bool {
        !trimmedName.isEmpty && isEmailValid
    }

    private enum SetupSyncError: Error {
        case timedOut
    }

    private func withTimeout<T>(
        seconds: Double,
        operation: @escaping () async throws -> T
    ) async throws -> T {
        try await withThrowingTaskGroup(of: T.self) { group in
            group.addTask {
                try await operation()
            }

            group.addTask {
                try await Task.sleep(
                    for: .seconds(seconds)
                )
                throw SetupSyncError.timedOut
            }

            guard let result = try await group.next() else {
                throw SetupSyncError.timedOut
            }

            group.cancelAll()
            return result
        }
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
                (
                    Text("Required ")
                        .foregroundStyle(.secondary)
                        + Text("*")
                        .foregroundStyle(.red)
                )
                .font(.system(size: 14, weight: .semibold))
                .frame(maxWidth: .infinity, alignment: .leading)

                (
                    Text(StaticContent.placeHolderContent)
                        .foregroundStyle(.primary)
                        + Text(" *")
                        .foregroundStyle(.red)
                )
                .font(.system(size: 18, weight: .semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
                TextField(
                    StaticContent.placeHolderContent,
                    text: $senderName
                )
                .textFieldStyle(.roundedBorder)

                (
                    Text(StaticContent.Setup.emailAddressPlaceholder)
                        .foregroundStyle(.primary)
                        + Text(" *")
                        .foregroundStyle(.red)
                )
                .font(.system(size: 18, weight: .semibold))
                .frame(maxWidth: .infinity, alignment: .leading)

                TextField(
                    StaticContent.Setup.emailAddressPlaceholder,
                    text: $email
                )
                .textFieldStyle(.roundedBorder)
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

                if shouldShowEmailError {
                    Text("Enter a valid email address.")
                        .font(.caption)
                        .foregroundStyle(.red)
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                }

                Button {
                    guard isFormValid else {
                        return
                    }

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
                .disabled(!isFormValid || isLoading)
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
            AnalyticsManager.shared.capture(
                .setupViewDisplayed,
                screen: .setup
            )
            Task {
                do {
                    let configs = try await SupabaseManager.shared.getConfig()
                    if configs.privacyPolicyURL.isEmpty
                        || configs.termsURL.isEmpty
                        || configs.supportEmail.isEmpty
                    {
                        return
                    }
                    appConfigViewModel.load(config: configs)
                    // Use configs if needed
                } catch {
                    AnalyticsManager.shared.logError("Failed to fetch configs: \(error.localizedDescription)", attributes: [
                        StaticContent.InvoiceList.emailLabel: userViewModel.email,
                    ])
                }
            }
        }
    }

    @MainActor
    func saveAndProceed() async {
        AnalyticsManager.shared.capture(
            .onboardingContinueTapped,
            screen: .setup,
            properties: [
                StaticContent.InvoiceList.emailLabel: email,
                "name": senderName,
            ]
        )
        isLoading = true

        let cleanName = senderName
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let cleanEmail = email
            .trimmingCharacters(in: .whitespacesAndNewlines)

        // Supabase is now best-effort background sync.
        Task {
            do {
                let user = try await withTimeout(seconds: 10) {
                    try await SupabaseManager.shared
                        .createOrUpdateUser(
                            email: cleanEmail,
                            name: cleanName
                        )
                }

                userViewModel.updatePremium(user.isPremium)
                userViewModel.updateFreeQuotaExhausted(
                    user.freeQuotaExhausted
                )

            } catch SetupSyncError.timedOut {
                AnalyticsManager.shared.logError(
                    "User creation timed out",
                    attributes: [
                        StaticContent.InvoiceList.emailLabel: cleanEmail,
                        "name": cleanName,
                    ]
                )

            } catch is CancellationError {
                AnalyticsManager.shared.logError(
                    "User creation cancelled",
                    attributes: [
                        StaticContent.InvoiceList.emailLabel: cleanEmail,
                        "name": cleanName,
                    ]
                )

            } catch {
                let attributes: [String: String] = [
                    "error": String(describing: error),
                    "localizedDescription": error.localizedDescription,
                    StaticContent.InvoiceList.emailLabel: cleanEmail,
                    "name": cleanName,
                ]

                AnalyticsManager.shared.logError(
                    "User creation failed",
                    attributes: attributes
                )
            }
            userViewModel.updateName(cleanName)
            userViewModel.updateEmail(cleanEmail)

            AnalyticsManager.shared.identifyUser(email: cleanEmail)

            let attributes: [String: String] = [
                "message": "set up completed successfully",
                StaticContent.InvoiceList.emailLabel: cleanEmail,
                "name": cleanName,
                "screen": "setup_view",
                "$screen_name": "Set Up View",
            ]

            AnalyticsManager.shared.capture(
                .setupCompleted,
                screen: .setup,
                properties: attributes
            )

            // Proceed only after the network attempt has completed.
            appState.route = .invoices
        }
    }
}
