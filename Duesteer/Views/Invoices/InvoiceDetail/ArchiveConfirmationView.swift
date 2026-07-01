import SwiftUI

struct ArchiveConfirmationView: View {
    @Binding var isPresented: Bool
    var onConfirm: (ArchiveCategory, String?) -> Void
    var invoice: Invoice
    var recoveryState: RecoveryState
    @State private var selectedReason: ArchiveCategory? = .manual
    @State private var note: String = ""
    
    private var overdueText: String {
        let days = recoveryState.daysOverdue

        if days <= 0 {
            return StaticContent.ArchiveConfirmation.dueTodayMessage(formattedAmount: invoice.formattedAmount)
        } else if days == 1 {
            return StaticContent.ArchiveConfirmation.overdueByOneDayMessage(formattedAmount: invoice.formattedAmount)
        } else {
            return StaticContent.ArchiveConfirmation.overdueByDaysMessage(formattedAmount: invoice.formattedAmount, days: days)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                Image(systemName: StaticContent.ArchiveConfirmation.icon)
                    .font(.system(size: 40))
                    .foregroundColor(.red)
                    .padding(.top, 10)
                Text(StaticContent.ArchiveConfirmation.archiveAndStopRecovery).font(
                    .system(size: 20, weight: .bold, design: .rounded)
                )

                VStack(alignment: .leading, spacing: 12) {
                    Text(
                        "\(overdueText)"
                    )
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)


                    ForEach(ArchiveCategory.lossReasons, id: \.self) { reason in
                        Button {
                            selectedReason = reason
                        } label: {
                            HStack {
                                Text(reason.displayName)

                                Spacer()

                                if selectedReason == reason {
                                    Image(systemName: "checkmark")
                                        .font(.headline)
                                }
                            }
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(10)
                        }
                        .buttonStyle(.plain)
                    }

                    TextField(StaticContent.ArchiveConfirmation.notePlaceholder, text: $note)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(.horizontal)
            }
            .padding(.vertical, 24)

            VStack(spacing: 12) {
                // Confirm Action
                Button {
                    onConfirm(
                        selectedReason ?? .manual,
                        note.isEmpty ? nil : note
                    )
                    withAnimation { isPresented = false }
                } label: {
                    Text(StaticContent.ArchiveConfirmation.archiveAndStopRecovery)
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.red)
                        .cornerRadius(14)
                }

                // Cancel Action
                Button {
                    withAnimation { isPresented = false }
                } label: {
                    Text(StaticContent.ArchiveConfirmation.cancelButton)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .padding(.vertical, 8)
                }
            }
            .padding([.horizontal, .bottom], 20)
        }
        .background(Color(UIColor.systemBackground))
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.2), radius: 20)
        .padding(.horizontal, 35)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}

