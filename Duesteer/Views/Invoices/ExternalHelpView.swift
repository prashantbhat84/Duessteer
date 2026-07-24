//
//  ExternalHelpView.swift
//  Duesteer
//
//  Created by Prashant Bhat on 06/06/26.
//

import SwiftUI

struct ExternalHelpView: View {
    let invoice: Invoice
    @Environment(UserViewModel.self)
    private var userViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(StaticContent.ExternalHelp.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text(
                        StaticContent.ExternalHelp.subtitle
                    )
                    .foregroundStyle(.secondary)
                }

                HelpCard(
                    icon: StaticContent.ExternalHelp.contactClientIcon,
                    title: StaticContent.ExternalHelp.contactClientTitle,
                    description:
                    StaticContent.ExternalHelp.contactClientDescription
                )

                HelpCard(
                    icon: StaticContent.ExternalHelp.reviewAgreementIcon,
                    title: StaticContent.ExternalHelp.reviewAgreementTitle,
                    description:
                    StaticContent.ExternalHelp.reviewAgreementDescription
                )

                HelpCard(
                    icon: StaticContent.ExternalHelp.seekAdviceIcon,
                    title: StaticContent.ExternalHelp.seekAdviceTitle,
                    description:
                    StaticContent.ExternalHelp.seekAdviceDescription
                )

                HelpCard(
                    icon: StaticContent.ExternalHelp.dueSteerDisclaimerIcon,
                    title: StaticContent.ExternalHelp.dueSteerDisclaimer,
                    description:
                    StaticContent.ExternalHelp.dueSteerDescription
                )
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            AnalyticsManager.shared.capture(.externalActionViewed, screen: .externalAction, properties: [
                StaticContent.InvoiceList.emailLabel: userViewModel.email,
                StaticContent.InvoiceList.screenLabel: StaticContent.ExternalAction.screenLabelValue,
                StaticContent.postHogScreenLabel: StaticContent.ExternalAction.postHogLabelValue,
            ])
            invoice.softDelete(reason: .externalHelpRequired, note: "")
        }
    }
}

struct HelpCard: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.blue)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)

                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}


