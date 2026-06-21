//
//  ResolveDisputeModal.swift
//  PayChaser
//
//  Created by Prashant Bhat on 25/04/26.
//

import SwiftUI

struct ResolveDisputeModal: View {
    var onComplete: (DisputeResolver) -> Void

    @State private var selectedOption: Option = .promised
    @State private var selectedDate: Date = Date()

    enum Option: CaseIterable {
        case paid, promised, declined

        var title: String {
            switch self {
            case .paid: return StaticContent.ResolveDisputeModal.clientPaid
            case .promised: return StaticContent.ResolveDisputeModal.clientPromisedPayment
            case .declined: return StaticContent.ResolveDisputeModal.clientDeclined
            }
        }

        var subtitle: String {
            switch self {
            case .paid: return StaticContent.ResolveDisputeModal.clientPaidSubtitle
            case .promised: return StaticContent.ResolveDisputeModal.clientPromisedPaymentSubtitle
            case .declined: return StaticContent.ResolveDisputeModal.clientDeclinedSubtitle
            }
        }
    }

    var body: some View {
        VStack(spacing: 24) {
            // Drag indicator (Provided by .presentationDetents automatically usually,
            // but keeping custom styling if needed)
            Capsule()
                .frame(width: 36, height: 5)
                .foregroundColor(Color(.systemGray4))
                .padding(.top, 12)

            Text(StaticContent.ResolveDisputeModal.disputeResolutionQuestion)
                .font(.system(size: 20, weight: .bold, design: .rounded))

            // OPTIONS LIST
            VStack(spacing: 12) {
                ForEach(Option.allCases, id: \.self) { option in
                    OptionCard(
                        option: option,
                        isSelected: selectedOption == option
                    ) {
                        selectedOption = option
                    }
                }
            }

            // DATE PICKER (Integrated smoothly)
            if selectedOption == .promised || selectedOption == .paid {
                HStack {
                    Label(
                        selectedOption == .paid
                        ? StaticContent.ResolveDisputeModal.receivedDate : StaticContent.ResolveDisputeModal.expectedDate,
                        systemImage: StaticContent.ResolveDisputeModal.selectedOptionImage
                    )
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    Spacer()
                    DatePicker(
                        "",
                        selection: $selectedDate,
                        in: Date()...,
                        displayedComponents: .date
                    )
                    .labelsHidden()
                }
                .padding(.horizontal, 4)
            }

            Spacer()

            // DYNAMIC INFO BOX
            infoBox

            // ACTION BUTTON
            Button(action: submit) {
                Text(buttonTitle)
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        selectedOption == .declined ? Color.red : Color.blue
                    )
                    .foregroundColor(.white)
                    .cornerRadius(16)
            }
        }
        .padding([.horizontal, .bottom], 24)
    }

    // MARK: - Subviews

    private var infoBox: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: StaticContent.ResolveDisputeModal.infoCircleImage)
                .foregroundColor(.orange)

            Text(infoText)
                .font(.footnote)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
    }

    // MARK: - Helpers

    var infoText: String {
        switch selectedOption {
        case .paid:
            return    StaticContent.ResolveDisputeModal.infoTextPaid
        case .promised:
            return StaticContent.ResolveDisputeModal.infoTextPaused
        case .declined:
            return StaticContent.ResolveDisputeModal.infoTextDeclined
        }
    }

    var buttonTitle: String {
        switch selectedOption {
        case .paid: return StaticContent.InvoiceList.markAsPaidButton
        case .promised: return StaticContent.ResolveDisputeModal.setFollowUp
        case .declined: return StaticContent.InvoiceList.archiveInvoiceButton
        }
    }

    func submit() {
        if validate() != nil {

            return
        }
        switch selectedOption {
        case .paid:
            onComplete(.paid(date: selectedDate))

        case .promised:
            onComplete(.promised(date: selectedDate))

        case .declined:
            onComplete(.declined)
        }
    }
    func validate() -> String? {
        let today = Calendar.current.startOfDay(for: Date())

        switch selectedOption {

        case .promised:
            if selectedDate < today {
                return StaticContent.ResolveDisputeModal.selectedDateLessText
            }

        case .paid:
            if selectedDate > Date() {
                return StaticContent.ResolveDisputeModal.selectedDateMoreText
            }

        case .declined:
            return nil
        }

        return nil
    }

    // MARK: - Supporting Views

    struct OptionCard: View {
        let option: ResolveDisputeModal.Option
        let isSelected: Bool
        let action: () -> Void

        var body: some View {
            Button(action: action) {
                HStack(spacing: 16) {
                    Image(
                        systemName: isSelected
                        ? StaticContent.ResolveDisputeModal.isSelectedTrue : StaticContent.ResolveDisputeModal.isSelectedFalse
                    )
                    .font(.title3)
                    .foregroundColor(isSelected ? .blue : .gray)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(option.title)
                            .font(.body)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        Text(option.subtitle)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding()
                .background(isSelected ? Color.blue.opacity(0.05) : Color.clear)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            isSelected ? Color.blue : Color(.systemGray5),
                            lineWidth: isSelected ? 2 : 1
                        )
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}
