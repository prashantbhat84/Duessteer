import SwiftData
//
//  PauseEscalationView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 22/03/26.
//
import SwiftUI

struct PauseEscalationView: View {
    @Binding var isPresented: Bool
    @Binding var path: NavigationPath
    let canEscalate: Bool
    let invoice: Invoice

    // MARK: - State

    @State private var selection: PauseReason? = nil
    @State private var promisedDate = Date().addingTimeInterval(86400 * 7)  // Default to 7 days from now
    @State private var isShowingCalendar = false
    enum PauseReason {
        case promised, disputed
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Drag Indicator
                Capsule()
                    .fill(Color.secondary.opacity(0.3))
                    .frame(width: 36, height: 5)
                    .frame(maxWidth: .infinity)

                Text(StaticContent.PauseEscalation.question)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .padding(.top, 8)

                VStack(spacing: 16) {
                    // Option 1: Promised Payment
                    SelectionCard(
                        title: StaticContent.PauseEscalation.promisedPaymentTitle,
                        subtitle:
                            StaticContent.PauseEscalation.promisedPaymentSubtitle,
                        icon: StaticContent.PauseEscalation.promisedPaymentIcon,
                        isSelected: selection == .promised
                    ) {
                        withAnimation(.spring()) { selection = .promised }
                    }

                    if selection == .promised {
                        promisedDetailsView
                            .transition(
                                .move(edge: .top).combined(with: .opacity)
                            )
                    }

                    // Option 2: Disputed
                    SelectionCard(
                        title: StaticContent.PauseEscalation.disputedTitle,
                        subtitle:
                            StaticContent.PauseEscalation.disputedSubtitle,
                        icon: StaticContent.PauseEscalation.disputedIcon,
                        isSelected: selection == .disputed
                    ) {
                        withAnimation(.spring()) { selection = .disputed }
                    }

                    if selection == .disputed {
                        disputeWarningView
                            .transition(
                                .move(edge: .top).combined(with: .opacity)
                            )
                    }
                }

                Spacer(minLength: 40)

                // MARK: - Actions

                VStack(spacing: 12) {
                    Button(action: {
                        // Logic to update invoice status
                        if selection == .promised {
                            invoice.pauseWithPromise(
                                until: promisedDate,
                                source: .clientRequestedExtension
                            )
                        } else if selection == .disputed {
                            invoice.pauseForDispute()
                        }
                        try? invoice.modelContext?.save()
                        isPresented = false
                    }) {
                        Text(primaryButtonLabel)
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                selection == nil
                                    ? Color.gray.opacity(0.5) : Color.blue
                            )
                            .cornerRadius(14)
                    }
                    .disabled(selection == nil)

                    Button(secondaryButtonLabel) {
                        isPresented = false
                        if canEscalate {
                            path.append(AppRoute.escalationLadder(invoice))
                        }

                    }
                    .font(.subheadline)
                    .foregroundColor(.blue)
                    //                    .disabled(disabled: )
                }
            }
            .padding([.horizontal, .bottom], 24)
            .padding(.top, 12)
            .background(Color(UIColor.systemBackground))
            .cornerRadius(24, corners: [.topLeft, .topRight])
        }
    }

    // MARK: - Updated Subviews

    private var promisedDetailsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 1. Date Display Button
            Button(action: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    isShowingCalendar.toggle()
                }
            }) {
                Text(formattedFullDate)
                    .font(.system(.body, design: .rounded))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(.secondarySystemFill))
                    .cornerRadius(8)
                    .foregroundColor(.blue)
            }
            .zIndex(10)

            // 2. Calendar Container
            if isShowingCalendar {
                VStack(spacing: 0) {
                    DatePicker(
                        StaticContent.PauseEscalation.selectDateLabel,
                        selection: $promisedDate,
                        in: Date()...,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                    .padding(10)
                    .frame(minHeight: 340)
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    .shadow(
                        color: Color.black.opacity(0.1),
                        radius: 10,
                        x: 0,
                        y: 5
                    )
                    .onChange(of: promisedDate) { _, _ in
                        // Auto-close after selection
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            withAnimation(.spring()) {
                                isShowingCalendar = false
                            }
                        }
                    }
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(5)
                // THE FIX: Put the tap shield in the background of the calendar VStack
                // This ensures it doesn't take up space in the main layout
                .background(
                    Color.black.opacity(0.001)
                        .frame(width: 2000, height: 2000)  // Cover everything
                        .onTapGesture {
                            withAnimation(.spring()) {
                                isShowingCalendar = false
                            }
                        }
                )
            }

            // 3. Info Box
            InfoBox(
                text:
                    StaticContent.PauseEscalation.remindersStopUntilMessage(dateText: formattedShortDate),
                color: .orange
            )
            .zIndex(1)
        }
        .padding(.leading, 44)
    }

    private var disputeWarningView: some View {
        InfoBox(
            text:
                StaticContent.PauseEscalation.disputeWarningMessage,
            color: .red
        )
        .padding(.leading, 44)
    }

    // MARK: - Helpers

    private var formattedShortDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"  // e.g., "Apr 19"
        return formatter.string(from: promisedDate)
    }

    // MARK: - Helper for the trigger button text

    private var formattedFullDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy"
        return formatter.string(from: promisedDate)
    }

    private var primaryButtonLabel: String {
        switch selection {
        case .promised:
            return StaticContent.PauseEscalation.pauseUntilButton(dateText: formattedShortDate)
        case .disputed:
            return StaticContent.PauseEscalation.pauseEscalationButton
        case .none:
            return StaticContent.PauseEscalation.selectReasonButton
        }
    }
    private var secondaryButtonLabel: String {
        return canEscalate ? StaticContent.PauseEscalation.sendNextEscalationButton : StaticContent.PauseEscalation.backToInvoiceDetailsButton

    }

}

// MARK: - Helper Components

struct SelectionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                Image(
                    systemName: isSelected ? "checkmark.circle.fill" : "circle"
                )
                .foregroundColor(isSelected ? .blue : .secondary)
                .font(.system(size: 22))

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: icon)
                            .font(.caption)
                        Text(title)
                            .font(.headline)
                    }
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct InfoBox: View {
    let text: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: StaticContent.ResolveDisputeModal.infoCircleImage)
            Text(text)
                .font(.caption)
        }
        .padding(12)
        .foregroundColor(color)
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

/// Extension for specific corners
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
