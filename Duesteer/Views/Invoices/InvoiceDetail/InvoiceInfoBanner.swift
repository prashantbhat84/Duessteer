//
//  InvoiceInfoBanner.swift
//  PayChaser
//
//  Created by Prashant Bhat on 16/04/26.
//

// import SwiftUI

// struct InvoiceInfoBanner: View {
//     let title: String
//     let subtitle: String
//     var tooltipText: String? = nil

//     @State private var showTooltip = false

//     var body: some View {
//         HStack(alignment: .top, spacing: 12) {
//             Image(systemName: StaticContent.InvoiceDetail.invoiceInfoBannerImage)
//                 .font(.largeTitle)
//                 .foregroundColor(.orange)

//             VStack(alignment: .leading, spacing: 4) {
//                 HStack(alignment: .firstTextBaseline, spacing: 6) {
//                     Text(title)
//                         .font(.subheadline)
//                         .fontWeight(.bold)
//                         .foregroundColor(.primary)

//                     if let tooltipText {
//                         Button {
//                             showTooltip = true
//                         } label: {
//                             Image(
//                                 systemName: StaticContent.InvoiceDetail
//                                     .tooltipInfoImage
//                             )
//                             .font(.subheadline)
//                             .foregroundColor(.orange)
//                         }
//                         .buttonStyle(.borderless)
//                         .popover(isPresented: $showTooltip) {
//                             Text(tooltipText)
//                                 .font(.caption)
//                                 .foregroundColor(.secondary)
//                                 .padding()
//                                 .frame(maxWidth: 280)
//                                 .presentationCompactAdaptation(.popover)
//                         }
//                     }
//                 }

//                 Text(subtitle)
//                     .font(.caption)
//                     .foregroundColor(.secondary)
//             }

//             Spacer()
//         }
//         .padding()
//         .background(Color.orange.opacity(0.1))
//         .cornerRadius(12)
//         .overlay(
//             RoundedRectangle(cornerRadius: 12)
//                 .stroke(Color.orange.opacity(0.2), lineWidth: 1)
//         )
//     }
// }

import SwiftUI

struct InvoiceInfoBanner: View {
    let title: String
    let subtitle: String
    var tooltipText: String? = nil

    @State private var showTooltip = false

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: StaticContent.InvoiceDetail.invoiceInfoBannerImage)
                .font(.largeTitle)
                .foregroundColor(.orange)

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                        .fixedSize(horizontal: false, vertical: true)

                    if tooltipText != nil {
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showTooltip.toggle()
                            }
                        } label: {
                            Image(
                                systemName: StaticContent.InvoiceDetail
                                    .tooltipInfoImage
                            )
                            .font(.subheadline)
                            .foregroundColor(.orange)
                        }
                        .buttonStyle(.plain)
                    }
                }

                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if showTooltip, let tooltipText {
                    Text(tooltipText)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white.opacity(0.75))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }

            Spacer(minLength: 0)
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.orange.opacity(0.2), lineWidth: 1)
        )
    }

    static func externalRecoveryTooltip(appName: String) -> String {
        "These are next steps outside \(appName), such as professional advice, recovery services, legal support, or a formal claim where appropriate."
    }
}
