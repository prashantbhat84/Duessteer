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
    @Environment(UserViewModel.self)
    private var userViewModel
    let onPurchaseSuccess: (() -> Void)?
    let showPreviouslyUsedAllowanceMessage: Bool
    @State private var selectedPlan: PlanType = .yearly
    @State private var isPurchasing = false

    enum PlanType {
        case monthly
        case yearly
    }
    init(onPurchaseSuccess: (() -> Void)? = nil, showPreviouslyUsedAllowanceMessage: Bool = false) {
        self.onPurchaseSuccess = onPurchaseSuccess
        self.showPreviouslyUsedAllowanceMessage = showPreviouslyUsedAllowanceMessage
    }

    private var selectedProduct: Product? {
        switch selectedPlan {
        case .monthly:
            return subscriptionManager.products.first {
                $0.id == StaticContent.paywall.monthlyPremium
            }

        case .yearly:
            return subscriptionManager.products.first {
                $0.id == StaticContent.paywall.yearlyPremium
            }
        }
    }
    private var monthlyProduct: Product? {
        subscriptionManager.products.first {
            $0.id == StaticContent.paywall.monthlyPremium
        }
    }

    private var yearlyProduct: Product? {
        subscriptionManager.products.first {
            $0.id == StaticContent.paywall.yearlyPremium
        }
    }
    private var yearlyPriceText: String {
        if let yearlyProduct {
            return "\(yearlyProduct.displayPrice)\(StaticContent.paywall.perYear)"
        }

        return appConfigViewModel.yearlyPriceDisplay
    }

    private var monthlyPriceText: String {
        if let monthlyProduct {
            return "\(monthlyProduct.displayPrice)\(StaticContent.paywall.perMonth)"
        }

        return appConfigViewModel.monthlyPriceDisplay
    }
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                heroSection
                if showPreviouslyUsedAllowanceMessage {
                        previouslyUsedAllowanceNotice
                    }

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
        .onAppear(){
            AnalyticsManager.shared.capture(.paywallViewed,screen: .paywall, properties: [
                StaticContent.InvoiceList.emailLabel : userViewModel.email,
                StaticContent.InvoiceList.screenLabel: StaticContent.paywall.screenLabelValue,
                StaticContent.postHogScreenLabel: StaticContent.paywall.postHogLabelValue,
            ])
        }

    }
    
        
}

// MARK: - Hero

extension PaywallView {
    fileprivate var heroSection: some View {
        VStack(spacing: 12) {
            Image(systemName: StaticContent.paywall.paywallCrownImage)
                .font(.system(size: 30))
                .foregroundStyle(.yellow)

            Text(StaticContent.paywall.mainText)
                .font(.system(size: 32, weight: .bold))
                .multilineTextAlignment(.center)

            Text(StaticContent.paywall.secondaryText)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }
}
// Mark: - Used upa allowence message
extension PaywallView {
    fileprivate var previouslyUsedAllowanceNotice: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "info.circle.fill")
                .foregroundStyle(.blue)
                .font(.title3)

            VStack(alignment: .leading, spacing: 6) {
                Text(
                    "Your free invoice allowance has already been used on this account."
                )
                .font(.subheadline.bold())

                Text(
                    "Reinstalling DueSteer removes locally stored invoices, but it does not reset the free allowance."
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.blue.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Features

extension PaywallView {
    fileprivate var featuresSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            FeatureRow(title: StaticContent.paywall.unlimitedInvoiceText)

            FeatureRow(title: StaticContent.paywall.unlimitedWorkFlows)

            FeatureRow(title: StaticContent.paywall.professionalEmails)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Plans

extension PaywallView {
    fileprivate var planSection: some View {
        VStack(spacing: 16) {
            PlanCard(
                title: StaticContent.paywall.yearly,
                price: yearlyPriceText,
                subtitle: appConfigViewModel.yearlyMonthlyEquivalent,
                badge: appConfigViewModel.yearlyBadgeText,
                isSelected: selectedPlan == .yearly
            ) {
                selectedPlan = .yearly
            }

            PlanCard(
                title: StaticContent.paywall.monthly,
                price: monthlyPriceText,
                subtitle: nil,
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
                    AnalyticsManager.shared.capture(.purchaseStarted,screen: .paywall, properties: [
                        StaticContent.InvoiceList.emailLabel : userViewModel.email,
                        StaticContent.InvoiceList.screenLabel: StaticContent.paywall.screenLabelValue,
                        StaticContent.postHogScreenLabel: StaticContent.paywall.postHogLabelValue,
                    ])
                    isPurchasing = true

                    do {
                        let transaction =
                            try await subscriptionManager.purchase(product)
                        if transaction != nil {
                            AnalyticsManager.shared.capture(.purchaseCompleted,screen: .paywall, properties: [
                                StaticContent.InvoiceList.emailLabel : userViewModel.email,
                                StaticContent.InvoiceList.screenLabel: StaticContent.paywall.screenLabelValue,
                                StaticContent.postHogScreenLabel: StaticContent.paywall.postHogLabelValue
                            ])
                            onPurchaseSuccess?()
                            dismiss()
                        } else {
                            isPurchasing = false
                        }

                    } catch {
                        isPurchasing = false
                        AnalyticsManager.shared.capture(.purchaseFailed,screen: .paywall, properties: [
                            StaticContent.InvoiceList.emailLabel : userViewModel.email,
                            StaticContent.InvoiceList.screenLabel: StaticContent.paywall.screenLabelValue,
                            StaticContent.postHogScreenLabel: StaticContent.paywall.postHogLabelValue,
                            StaticContent.AddInvoice.errorTitle: error.localizedDescription
                        ])
                    }
                }
            } label: {
                if isPurchasing {
                    ProgressView(StaticContent.paywall.activatePremiumText)
                        .frame(maxWidth: .infinity)
                } else {
                    Text(selectedPlan == .monthly ? StaticContent.paywall.startMonthlyPremium : StaticContent.paywall.startPremium)
                        .frame(maxWidth: .infinity)
                }

            }
            .buttonStyle(.borderedProminent)
            .disabled(isPurchasing)

            Button(StaticContent.paywall.restorePurchase) {
                AnalyticsManager.shared.capture(.restorePurchasesTapped,screen: .paywall, properties: [
                    StaticContent.InvoiceList.emailLabel : userViewModel.email,
                    StaticContent.InvoiceList.screenLabel: StaticContent.paywall.screenLabelValue,
                    StaticContent.postHogScreenLabel: StaticContent.paywall.postHogLabelValue,
                    
                ])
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
            .disabled(isPurchasing || selectedProduct == nil)

            Button(showPreviouslyUsedAllowanceMessage
                   ? StaticContent.paywall.notNowText
                   : StaticContent.paywall.freePlanText) {
                dismiss()
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Legal

extension PaywallView {
    fileprivate var legalSection: some View {
        VStack(spacing: 8) {
            Text(
                StaticContent.paywall.terms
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
            Image(systemName: StaticContent.paywall.featureImage)
                .foregroundStyle(.green)

            Text(title)

            Spacer()
        }
    }
}

struct PlanCard: View {
    let title: String
    let price: String
    let subtitle: String?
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
                if let subtitleText = subtitle {
                    Text(subtitleText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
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

