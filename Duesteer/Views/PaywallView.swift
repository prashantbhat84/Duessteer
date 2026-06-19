//
//  PaywallView.swift
//  Duesteer
//
//  Created by Prashant Bhat on 15/06/26.
//

import StoreKit
import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppConfigViewModel.self)
    private var appConfigViewModel
    @Environment(SubscriptionManager.self)
    private var subscriptionManager
    let onPurchaseSuccess: (() -> Void)?
    @State private var selectedPlan: PlanType = .yearly
    @State private var isPurchasing = false

    enum PlanType {
        case monthly
        case yearly
    }
    init(onPurchaseSuccess: (() -> Void)? = nil) {
        self.onPurchaseSuccess = onPurchaseSuccess
    }

    private var selectedProduct: Product? {
        switch selectedPlan {
        case .monthly:
            return subscriptionManager.products.first {
                $0.id == "premium_monthly"
            }

        case .yearly:
            return subscriptionManager.products.first {
                $0.id == "premium_yearly"
            }
        }
    }
    private var monthlyProduct: Product? {
        subscriptionManager.products.first {
            $0.id == "premium_monthly"
        }
    }

    private var yearlyProduct: Product? {
        subscriptionManager.products.first {
            $0.id == "premium_yearly"
        }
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

    }
}

// MARK: - Hero

extension PaywallView {
    fileprivate var heroSection: some View {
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

extension PaywallView {
    fileprivate var featuresSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            FeatureRow(title: "Unlimited invoice tracking")

            FeatureRow(title: "Unlimited recovery workflows")

            FeatureRow(title: "Professional escalation emails")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Plans

extension PaywallView {
    fileprivate var planSection: some View {
        VStack(spacing: 16) {
            PlanCard(
                title: "YEARLY",
                price: "\(yearlyProduct?.displayPrice ?? "$59.99")/year",
                badge: "SAVE 50%",
                isSelected: selectedPlan == .yearly
            ) {
                selectedPlan = .yearly
            }

            PlanCard(
                title: "MONTHLY",
                price: "\(monthlyProduct?.displayPrice ?? "$9.99")/month",
                badge: nil,
                isSelected: selectedPlan == .monthly
            ) {
                selectedPlan = .monthly
            }
        }
    }
}

// MARK: - Actions

extension PaywallView {
    fileprivate var actionSection: some View {
        VStack(spacing: 16) {
            Button {
                Task {

                    guard let product = selectedProduct else {
                        return
                    }
                    isPurchasing = true

                    do {
                        let transaction =
                            try await subscriptionManager.purchase(product)
                        if transaction != nil {
                            onPurchaseSuccess?()
                            dismiss()
                        } else {
                            isPurchasing = false
                        }

                    } catch {
                        isPurchasing = false
                        print(error)
                    }
                }
            } label: {
                if isPurchasing {
                    ProgressView("Activating Premium ...")
                        .frame(maxWidth: .infinity)
                } else {
                    Text("Start Premium")
                        .frame(maxWidth: .infinity)
                }

            }
            .buttonStyle(.borderedProminent)
            .disabled(isPurchasing)

            Button("Restore Purchases") {
                Task {
                    isPurchasing = true
                    await subscriptionManager.restorePurchases()
                    if subscriptionManager.hasActiveSubscription {
                        onPurchaseSuccess?()
                        dismiss()
                    } else {
                        isPurchasing = false
                    }
                }
            }
            .disabled(isPurchasing)

            Button("Continue with Free Plan") {
                dismiss()
            }
            .foregroundStyle(.secondary).underline()
        }
    }
}

// MARK: - Legal

extension PaywallView {
    fileprivate var legalSection: some View {
        VStack(spacing: 8) {
            Text(
                "By subscribing you agree to our Terms & Conditions and Privacy Policy."
            )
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
