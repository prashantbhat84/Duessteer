//
//  SettingsSheetView.swift
//  Duesteer
//
//  Created by Prashant Bhat on 14/06/26.
//

import Foundation
import SwiftData
import SwiftUI
import UserNotifications

/// Local error to represent delete account failures specific to this view
private enum DeleteAccountError: Error {
    case missingEmail
    case remoteDeleteFailed
}

enum AppInfo {
    static var versionString: String {
        let version =
            Bundle.main.infoDictionary?[StaticContent.settings.version]
                as? String ?? StaticContent.unknown

        let build =
            Bundle.main.infoDictionary?[StaticContent.settings.build]
                as? String ?? StaticContent.unknown

        return "\(version) (\(build))"
    }
}

struct SettingsSheetView: View {
    @Environment(\.modelContext) private var modelContext

    @Environment(\.openURL) private var openURL

    let onUpgradeTapped: () -> Void

    @Environment(UserViewModel.self)
    private var userViewModel

    @Environment(AppConfigViewModel.self)
    private var appConfigViewModel

    @Environment(SubscriptionManager.self)
    private var subscriptionManager

    @Environment(\.dismiss) private var dismiss

    @State private var showDeleteConfirmation = false
    @State private var selectedEmailDraft: EmailDraft?
    @State private var showEmailComposer = false
    @State private var showEmailCopiedAlert = false
    @State private var isDeleting = false
    private func openSupportEmail(_ type: SupportEmailType) {
        let supportEmail = appConfigViewModel.supportEmail
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !supportEmail.isEmpty else {
            return
        }

        let draft = EmailDraft(
            recipient: supportEmail,
            subject: type.subject,
            body: type.body(
                userEmail: userViewModel.email,
                appVersion: AppInfo.versionString
            )
        )

        // Determine analytics event based on support email type
        let eventType: AnalyticsEvent
        switch type {
        case .support:
            eventType = .supportTapped
        case .featureRequest:
            eventType = .featureRequest
        case .bugReport:
            eventType = .bugReport
        }

        AnalyticsManager.shared.capture(
            eventType,
            screen: .settings,
            properties: [
                StaticContent.InvoiceList.emailLabel: userViewModel.email,
                StaticContent.InvoiceList.screenLabel: StaticContent.InvoiceList.screenLabelValue,
            ]
        )

        if EmailSender.canSendMail() {
            selectedEmailDraft = EmailDraft(
                recipient: supportEmail,
                subject: type.subject,
                body: type.htmlBody(
                    userEmail: userViewModel.email,
                    appVersion: AppInfo.versionString
                ),
                isHTML: true
            )
            showEmailComposer = true
        } else {
            EmailClipboardService.copy(draft)
            showEmailCopiedAlert = true
        }
    }

    @MainActor
    private func deleteAllLocalAppData() throws {
        let events = try modelContext.fetch(FetchDescriptor<EscalationEvent>())
        for event in events {
            modelContext.delete(event)
        }

        let invoices = try modelContext.fetch(FetchDescriptor<Invoice>())
        for invoice in invoices {
            modelContext.delete(invoice)
        }

        try modelContext.save()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                     accountSection

                     subscriptionSection

                     supportSection

                     legalSection

                     aboutSection

                    dangerZoneSection
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
            .navigationTitle(StaticContent.settings.screenTitle)
            .navigationBarTitleDisplayMode(.large)
            .overlay {
                if isDeleting {
                    ZStack {
                        Color.black
                            .opacity(0.25)
                            .ignoresSafeArea()

                        VStack(spacing: 12) {
                            ProgressView()
                                .controlSize(.large)

                            Text(StaticContent.settings.deletingAccountMessage)
                                .font(.headline)
                        }
                        .padding(24)
                        .background(
                            .regularMaterial,
                            in: RoundedRectangle(cornerRadius: 16)
                        )
                    }
                    .allowsHitTesting(true)
                }
            }
            .alert(
                StaticContent.settings.deleteAccount,
                isPresented: $showDeleteConfirmation
            ) {
                Button(StaticContent.AddInvoice.cancelButton, role: .cancel) {}

                Button(
                    StaticContent.settings.deleteButton,
                    role: .destructive
                ) {
                    isDeleting = true

                    Task { @MainActor in
                        defer {
                            isDeleting = false
                        }

                        do {
                            let email = userViewModel.email
                                .trimmingCharacters(in: .whitespacesAndNewlines)

                            guard !email.isEmpty else {
                                throw DeleteAccountError.missingEmail
                            }

                            let deletedUserResponse =
                                try await SupabaseManager.shared.deleteUserAccount(
                                    email: email
                                )

                            guard deletedUserResponse else {
                                throw DeleteAccountError.remoteDeleteFailed
                            }

                            userViewModel.clearLocalUser()

                            do {
                                try deleteAllLocalAppData()
                            } catch {
                                AnalyticsManager.shared.logError(
                                    error.localizedDescription
                                )
                            }

                            UNUserNotificationCenter.current()
                                .removeAllPendingNotificationRequests()

                            UNUserNotificationCenter.current()
                                .removeAllDeliveredNotifications()

                            dismiss()

                        } catch {
                            AnalyticsManager.shared.capture(
                                .supabaseApiError,
                                screen: .settings,
                                properties: [
                                    "context": "delete_user_account",
                                    "message": error.localizedDescription,
                                    "email": userViewModel.email,
                                ]
                            )
                        }
                    }
                }

            } message: {
                Text(
                    StaticContent.settings.deleteMessage
                )
            }
        }
        .alert(StaticContent.settings.emailCopiedAlertTitle, isPresented: $showEmailCopiedAlert) {
            Button(StaticContent.settings.okButton, role: .cancel) {}
        } message: {
            Text(
                StaticContent.settings.emailNotAvailableMessage
            )
        }
        .sheet(isPresented: $showEmailComposer) {
            if let draft = selectedEmailDraft {
                MailView(
                    subject: draft.subject,
                    body: draft.body,
                    to: draft.recipient,
                    isHTML: draft.isHTML,
                    isShowing: $showEmailComposer
                ) { _ in
                    selectedEmailDraft = nil
                }
            }
        }
    }
}

// MARK: - Sections

private extension SettingsSheetView {
    var accountSection: some View {
        section(StaticContent.settings.account) {
            HStack(spacing: 12) {
                Image(systemName: StaticContent.settings.emailIconImage)
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(.green)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 4) {
                    Text(StaticContent.settings.emailAddress)
                        .font(.headline)
                    Text(userViewModel.email)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.trailing)

                    Text(StaticContent.settings.emailAddressInfo)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
    }

    var subscriptionSection: some View {
        section(StaticContent.settings.subscriptionTitle) {
            VStack(spacing: 0) {
                HStack {
                    Text(StaticContent.settings.currentPlan)
                    Spacer()

                    Text(
                        subscriptionManager.hasActiveSubscription
                            ? StaticContent.settings.premium
                            : StaticContent.settings.free
                    )
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.gray.opacity(0.15))
                    .clipShape(Capsule())
                }
                .padding()

                Divider()

                if subscriptionManager.hasActiveSubscription {
                    premiumContent
                } else {
                    freeContent
                }
            }
            .background(.background)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay {
                if !userViewModel.isPremium {
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(.purple.opacity(0.5), lineWidth: 1)
                }
            }
        }
    }

    var supportSection: some View {
        section(StaticContent.settings.supportTitle) {
            VStack(spacing: 0) {
                Button {
                    openSupportEmail(.support)
                } label: {
                    settingsRow(
                        icon: StaticContent.settings.supportIconImage,
                        color: .cyan,
                        title: StaticContent.settings.contactSupport,
                        subtitle: appConfigViewModel.supportEmail
                    )
                }
                .buttonStyle(.plain)

                Divider()

                Button {
                    openSupportEmail(.featureRequest)
                } label: {
                    settingsRow(
                        icon: StaticContent.settings.requestFeatureIcon,
                        color: .purple,
                        title: StaticContent.settings.requestFeatureTitle,
                        subtitle: StaticContent.settings.requestFeatureSubtitle
                    )
                }
                .buttonStyle(.plain)

                Divider()

                Button {
                    openSupportEmail(.bugReport)
                } label: {
                    settingsRow(
                        icon: StaticContent.settings.reportBugIcon,
                        color: .red,
                        title: StaticContent.settings.reportBugTitle,
                        subtitle: StaticContent.settings.reportBugSubtitle
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    var legalSection: some View {
        section(StaticContent.settings.legal) {
            VStack(spacing: 0) {
                Button {
                    if let url = URL(
                        string: appConfigViewModel.privacyPolicyURL
                    ) {
                        openURL(url)
                    }
                } label: {
                    settingsRow(
                        icon: StaticContent.settings.legalImage,
                        color: .blue,
                        title: StaticContent.settings.privacyPolicy
                    )
                }
                .buttonStyle(.plain)

                Divider()

                Button {
                    if let url = URL(string: appConfigViewModel.termsURL) {
                        openURL(url)
                    }
                } label: {
                    settingsRow(
                        icon: StaticContent.settings.termsImage,
                        color: .orange,
                        title: StaticContent.settings.termsOfService
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    var aboutSection: some View {
        section(StaticContent.settings.aboutTitle) {
            HStack {
                Image(
                    systemName: StaticContent.ResolveDisputeModal
                        .infoCircleImage
                )
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(.gray)
                .clipShape(RoundedRectangle(cornerRadius: 10))

                Text(StaticContent.settings.appVersion)
                    .font(.headline)

                Spacer()

                Text(AppInfo.versionString)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
    }

    var dangerZoneSection: some View {
        section(StaticContent.settings.dangerZoneTitle) {
            Button {
                showDeleteConfirmation = true
            } label: {
                Text(StaticContent.settings.deleteAccount)
                    .fontWeight(.medium)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .background(.background)
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
    }
}

// MARK: - Premium Views

private extension SettingsSheetView {
    var freeContent: some View {
        Button {
            onUpgradeTapped()
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: StaticContent.paywall.paywallCrownImage)
                    .foregroundStyle(.white)
                    .frame(width: 46, height: 46)
                    .background(.purple)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 8) {
                    Text(StaticContent.settings.premiumUpgradeText)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(.purple)

                    Label(
                        StaticContent.settings.recoverUnlimitedInvoicesText,
                        systemImage: StaticContent.settings.premiumContentImage
                    )

                    Label(
                        StaticContent.settings.advancedPaymentRecoveryText,
                        systemImage: StaticContent.settings.premiumContentImage
                    )

                    Text(StaticContent.settings.viewPlansText)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.purple)
                }

                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding()
    }

    var premiumContent: some View {
        HStack {
            Image(systemName: StaticContent.settings.premiumContentImage)
                .foregroundStyle(.green)

            Text(StaticContent.settings.activePremiumText)

            Spacer()
        }
        .padding()
    }
}

// MARK: - Reusable Components

private extension SettingsSheetView {
    func section<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            content()
                .background(.background)
                .clipShape(RoundedRectangle(cornerRadius: 18))
        }
    }

    func settingsRow(
        icon: String,
        color: Color,
        title: String,
        subtitle: String? = nil
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(color)
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)

                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Image(systemName: StaticContent.settings.settingsRowImage)
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding()
    }
}
