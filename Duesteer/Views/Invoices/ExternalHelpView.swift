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
                    Text("Next Steps")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text(
                        "Your automated recovery process is complete. If payment is still outstanding, consider the options below."
                    )
                    .foregroundStyle(.secondary)
                }

                HelpCard(
                    icon: "phone.fill",
                    title: "Contact the Client Directly",
                    description:
                        "A direct conversation may help clarify payment plans or outstanding issues."
                )

                HelpCard(
                    icon: "doc.text.fill",
                    title: "Review Your Agreement",
                    description:
                        "Check payment terms, due dates and any late-payment clauses."
                )

                HelpCard(
                    icon: "person.2.fill",
                    title: "Seek Professional Advice",
                    description:
                        "For larger unpaid amounts, consider consulting an accountant or debt recovery professional."
                )

            }
            .padding()

        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            AnalyticsManager.shared.capture(.externalActionViewed, screen: .externalAction, properties: [
                StaticContent.InvoiceList.emailLabel : userViewModel.email,
                StaticContent.InvoiceList.screenLabel: StaticContent.ExternalAction.screenLabelValue,
                StaticContent.postHogScreenLabel: StaticContent.ExternalAction.postHogLabelValue,
            ]
            )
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
