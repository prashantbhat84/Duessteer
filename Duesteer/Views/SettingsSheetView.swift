//
//  SettingsSheetView.swift
//  Duesteer
//
//  Created by Prashant Bhat on 14/06/26.
//

import Foundation
import SwiftUI

enum AppInfo {

    static var versionString: String {

        let version =
            Bundle.main.infoDictionary?["CFBundleShortVersionString"]
            as? String ?? "Unknown"

        let build =
            Bundle.main.infoDictionary?["CFBundleVersion"]
            as? String ?? "Unknown"

        return "\(version) (\(build))"
    }
}

struct SettingsSheetView: View {
    @Environment(\.openURL) private var openURL

    let onUpgradeTapped: () -> Void

    @Environment(UserViewModel.self)
    private var userViewModel

    @Environment(AppConfigViewModel.self)
    private var appConfigViewModel

    @Environment(SubscriptionManager.self)
    private var subscriptionManager

    @State private var showDeleteConfirmation = false
    //    @State private var showPayWall = false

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
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            //            .fullScreenCover(isPresented: $showPayWall) {
            //                PaywallView()
            //            }
            .alert(
                "Delete Account & Data",
                isPresented: $showDeleteConfirmation
            ) {

                Button("Cancel", role: .cancel) {}

                Button("Delete", role: .destructive) {
                    // TODO: Delete account
                }

            } message: {
                Text(
                    """
                    This will permanently remove all invoices, payment tracking history, reminders and PayChaser data.

                    This action cannot be undone.
                    """
                )
            }

        }

    }
}

// MARK: - Sections

extension SettingsSheetView {

    fileprivate var accountSection: some View {
        section("ACCOUNT") {

            HStack(spacing: 12) {

                Image(systemName: "envelope.fill")
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(.green)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 4) {
                    Text("Email Address")
                        .font(.headline)
                    Text(userViewModel.email)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.trailing)

                    Text("Email cannot be changed")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

            }
            .padding()
        }
    }

    fileprivate var subscriptionSection: some View {
        section("SUBSCRIPTION") {

            VStack(spacing: 0) {

                HStack {
                    Text("Current Plan")
                    Spacer()

                    Text(
                        subscriptionManager.hasActiveSubscription
                            ? "Premium" : "Free"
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

    fileprivate var supportSection: some View {
        section("SUPPORT") {

            settingsRow(
                icon: "message.fill",
                color: .cyan,
                title: "Contact Support",
                subtitle: appConfigViewModel.supportEmail
            )
        }
    }

    fileprivate var legalSection: some View {

        section("LEGAL") {

            VStack(spacing: 0) {

                Button {

                    if let url = URL(
                        string: appConfigViewModel.privacyPolicyURL
                    ) {
                        openURL(url)
                    }
                } label: {
                    settingsRow(
                        icon: "shield.fill",
                        color: .blue,
                        title: "Privacy Policy"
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
                        icon: "doc.text.fill",
                        color: .orange,
                        title: "Terms of Service"
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    fileprivate var aboutSection: some View {
        section("ABOUT") {

            HStack {

                Image(systemName: "info.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(.gray)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                Text("App Version")
                    .font(.headline)

                Spacer()

                Text(AppInfo.versionString)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
    }

    fileprivate var dangerZoneSection: some View {
        section("DANGER ZONE") {

            Button {
                showDeleteConfirmation = true
            } label: {

                Text("Delete Account & Data")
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

extension SettingsSheetView {

    fileprivate var freeContent: some View {

        Button {
            onUpgradeTapped()
        } label: {

            HStack(alignment: .top, spacing: 12) {

                Image(systemName: "crown.fill")
                    .foregroundStyle(.white)
                    .frame(width: 46, height: 46)
                    .background(.purple)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 8) {

                    Text("Upgrade to Premium")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(.purple)

                    Label(
                        "Recover unlimited invoices",
                        systemImage: "checkmark.circle.fill"
                    )

                    Label(
                        "Advanced payment recovery tools",
                        systemImage: "checkmark.circle.fill"
                    )

                    Text("View Plans →")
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

    fileprivate var premiumContent: some View {

        HStack {

            Image(systemName: "checkmark.seal.fill")
                .foregroundStyle(.green)

            Text("Premium Active")

            Spacer()
        }
        .padding()
    }
}

// MARK: - Reusable Components

extension SettingsSheetView {

    fileprivate func section<Content: View>(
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

    fileprivate func settingsRow(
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

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding()
    }
}
