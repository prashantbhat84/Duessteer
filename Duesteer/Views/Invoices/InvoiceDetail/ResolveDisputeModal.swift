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
            case .paid: return "Client paid"
            case .promised: return "Client promised payment"
            case .declined: return "Client declined"
            }
        }

        var subtitle: String {
            switch self {
            case .paid: return "Payment has been received"
            case .promised: return "They will pay on a specific date"
            case .declined: return "Client refused to pay"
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

            Text("What was the outcome of the dispute?")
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
                            ? "Date Received" : "Expected Date",
                        systemImage: "calendar"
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
            Image(systemName: "info.circle.fill")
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
            return
                "Reminders and escalation will stop permanently. The invoice will be marked as settled."
        case .promised:
            return
                "Reminders will pause until the selected date. Escalation resumes if still unpaid."
        case .declined:
            return
                "Invoice will be archived and recovery will stop. This cannot be undone."
        }
    }

    var buttonTitle: String {
        switch selectedOption {
        case .paid: return "Mark as Paid"
        case .promised: return "Set Follow-up Date"
        case .declined: return "Archive Invoice"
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
                return "Follow-up date must be today or in the future."
            }

        case .paid:
            if selectedDate > Date() {
                return "Payment date cannot be in the future."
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
                            ? "checkmark.circle.fill" : "circle"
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
