//
//  PaywallView.swift
//  Duesteer
//
//  Created by Prashant Bhat on 15/06/26.
//

import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPlan: PlanType = .yearly
    @Environment(AppConfigViewModel.self)
    private var appConfigViewModel

    enum PlanType {
        case monthly
        case yearly
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                heroSection

                featuresSection

                planSection

                actionSection

                legalSection
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarBackButtonHidden(true)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            print("paywall view")
            print(appConfigViewModel.monthlyProductId)
            print(appConfigViewModel.paywallHeadline)
            print(appConfigViewModel.yearlyBadgeText)
        }
    }
}

// MARK: - Hero

private extension PaywallView {
    var heroSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "crown.fill")
                .font(.system(size: 30))
                .foregroundStyle(.yellow)

            Text("Recover one invoice and the yearly plan pays for itself.")
                .font(.system(size: 32, weight: .bold))
                .multilineTextAlignment(.center)

            Text("Unlock unlimited invoice tracking and recovery workflows")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }
}

// MARK: - Features

private extension PaywallView {
    var featuresSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            FeatureRow(title: "Unlimited invoice tracking")

            FeatureRow(title: "Unlimited recovery workflows")

            FeatureRow(title: "Professional escalation emails")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Plans

private extension PaywallView {
    var planSection: some View {
        VStack(spacing: 16) {
            PlanCard(
                title: "YEARLY",
                price: "$59.99/year",
                badge: "SAVE 50%",
                isSelected: selectedPlan == .yearly
            ) {
                selectedPlan = .yearly
            }

            PlanCard(
                title: "MONTHLY",
                price: "$9.99/month",
                badge: nil,
                isSelected: selectedPlan == .monthly
            ) {
                selectedPlan = .monthly
            }
        }
    }
}

// MARK: - Actions

private extension PaywallView {
    var actionSection: some View {
        VStack(spacing: 16) {
            Button {} label: {
                Text("Start Premium")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)

            Button("Restore Purchases") {}

            Button("Continue with Free Plan") {
                dismiss()
            }
            .foregroundStyle(.secondary).underline()
        }
    }
}

// MARK: - Legal

private extension PaywallView {
    var legalSection: some View {
        VStack(spacing: 8) {
            Text("By subscribing you agree to our Terms & Conditions and Privacy Policy.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 12)
    }
}

// MARK: - Supporting Views

struct FeatureRow: View {
    let title: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)

            Text(title)

            Spacer()
        }
    }
}

struct PlanCard: View {
    let title: String
    let price: String
    let badge: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(title)
                        .font(.headline)

                    Spacer()

                    if let badge {
                        Text(badge)
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.green.opacity(0.15))
                            .clipShape(Capsule())
                    }
                }

                Text(price)
                    .font(.title3.bold())
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    isSelected ? Color.accentColor : Color.gray.opacity(0.3),
                    lineWidth: isSelected ? 2 : 1
                )
        )
    }
}

// #Preview {
//    NavigationStack {
//        PaywallView(path: NavigationPath)
//    }
// }
