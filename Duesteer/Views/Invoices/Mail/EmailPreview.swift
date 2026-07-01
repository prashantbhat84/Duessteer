import MessageUI
import SwiftData
import SwiftUI

struct EmailPreviewView: View {
    @Query private var settings: [UserSettings]
    @State private var showToast: Bool = false
    @State private var showBottomSheet = false
    @State private var showInterventionModal = false
    @State private var showFailureModal = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let invoice: Invoice
    let draft: EmailDraft
    var onComplete: () -> Void
    var onEscalationSuccess: () -> Void
    var onExitToDetail: () -> Void

    @Binding var path: NavigationPath
    @StateObject private var viewModel: EscalationViewModel

    // New states for Mail logic
    @State private var showMailSheet = false
    @State private var showMailError = false

    init(
        invoice: Invoice,
        draft: EmailDraft,
        path: Binding<NavigationPath>,
        onComplete: @escaping () -> Void,
        onEscalationSuccess: @escaping () -> Void,
        onExitToDetail: @escaping () -> Void
    ) {
        self.invoice = invoice
        self.draft = draft
        _path = path
        self.onComplete = onComplete
        self.onEscalationSuccess = onEscalationSuccess
        self.onExitToDetail = onExitToDetail

        _viewModel = StateObject(
            wrappedValue: EscalationViewModel(invoice: invoice)
        )
    }

    private var invoiceIDText: String {
        StaticContent.EmailPreview.invoiceIdText(invoiceNumber: viewModel.invoice.invoiceNumber)
    }

    private var amountText: String {
        String(format: StaticContent.EmailPreview.amountFormat, viewModel.invoice.amount)
    }

    private var daysOverdueText: String {
        if let days = viewModel.recoveryState?.daysOverdue {
            return StaticContent.EmailPreview.daysOverdueKnown(days: days)
        } else {
            return StaticContent.EmailPreview.daysOverdueUnknown
        }
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // Metadata Header
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(invoiceIDText)
                        Text(StaticContent.EmailPreview.bulletSeparator)
                        Text(invoice.formattedAmount)
                        Text(StaticContent.EmailPreview.bulletSeparator)
                    }
                }
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(UIColor.systemGray6).opacity(0.5))

                Divider()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(StaticContent.EmailPreview.sendingTo(email: invoice.clientEmail))

                            Text(draft.subject)
                                .bold()
                                .padding(.top, 4)
                        }
                        .font(.system(size: 17))

                        Divider()

                        Text(draft.body)
                            .font(.system(size: 17))
                            .lineSpacing(4)
                    }
                    .padding()
                }

                // Footer Buttons
                VStack(spacing: 12) {
                    Divider()

                    Text(
                        StaticContent.EmailPreview.readyToSendMessage
                    )
                    .font(.system(size: 14))
                    .foregroundColor(.primary)

                    // FIXED BUTTON SYNTAX
                    Button(action: {
                        if MFMailComposeViewController.canSendMail() {
                            showMailSheet = true
                        } else {
                            showMailError = true
                        }
                    }) {
                        Text(StaticContent.EmailPreview.sendViaEmailAppButton)
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.black)
                            .cornerRadius(8)
                    }

                    Button(action: { handleCopyEmail() }) {
                        Text(StaticContent.EmailPreview.copyEmailButton)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .padding(.bottom, 10)
                }
                .padding(.horizontal)
                .background(Color.white)
            }

            if showInterventionModal {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        // Optional: close on tap outside
                        // withAnimation { showIntervention = false }
                    }

                ReminderInterventionModal(
                    invoiceAmount: invoice.formattedAmount,
                    onContinue: {
                        withAnimation(.spring()) {
                            showInterventionModal = false
                            DispatchQueue.main.async {
                                showMailSheet = true
                            }
                        }
                    },
                    onSkip: {
                        withAnimation(.spring()) {
                            showInterventionModal = false
                            onExitToDetail()
                        }

                        // Action: User accepts not sending, stay on detail
                    }
                )

                .transition(.scale(scale: 0.9).combined(with: .opacity))
            }
            if showFailureModal {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        // Optional: close on tap outside
                        // withAnimation { showIntervention = false }
                    }

                EmailFailureModal(
                    onRetry: {
                        showFailureModal = false
                        DispatchQueue.main.async {
                            showMailSheet = true
                        }
                    },
                    onUseCopy: {
                        showFailureModal = false
                        //                        copyToClipboard()
                        handleCopyEmail()
                    }
                )

                .transition(.scale(scale: 0.9).combined(with: .opacity))
            }
            // Toast Overlay (Visible for 10 seconds)
            if showToast {
                VStack {
                    Spacer()
                    HStack(spacing: 10) {
                        Text(StaticContent.EmailPreview.emailCopiedToast)
                    }
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .padding(.vertical, 14)
                    .padding(.horizontal, 24)
                    .background(Color.black.opacity(0.9))
                    .cornerRadius(30)
                    .shadow(radius: 10)
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .bottom).combined(
                                with: .opacity
                            ),
                            removal: .opacity
                        )
                    )
                }
                .padding(.bottom, 120)
                .zIndex(1)
            }
        }
        .navigationTitle(StaticContent.EmailPreview.navigationTitle)
        .navigationBarTitleDisplayMode(.inline)
        // Error Alert
        .alert(StaticContent.EmailPreview.mailNotAvailableAlertTitle, isPresented: $showMailError) {
            Button(StaticContent.EmailPreview.copyEmailButton, role: .cancel) {

                handleCopyEmail()
            }
        } message: {
            Text(
                StaticContent.EmailPreview.mailNotAvailableMessage
            )
        }
        // Native Mail Sheet
        .sheet(isPresented: $showMailSheet) {
            MailView(
                subject: draft.subject,
                body: draft.body,
                to: viewModel.invoice.clientEmail,
                isShowing: $showMailSheet
            ) { result in
                // This 'result' comes from the Coordinator calling onFinish(actionResult)
                invoice.lastEmailActionResult = result
                showMailSheet = false
                if result == .sent {

                    onEscalationSuccess()
                }
                if result == .saved {
                    onExitToDetail()
                }
                if result == .cancelled {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        showInterventionModal = true
                    }
                }
                if result == .failed {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        showFailureModal = true
                    }
                }
            }

        }
        .sheet(isPresented: $showBottomSheet) {
            ConfirmEmailSentActionView(
                onMarkAsSent: {
                    showBottomSheet = false
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        onComplete()
                    }
                },
                onCancel: {
                    print("cancelled")
                    showBottomSheet = false
                    onExitToDetail()
                }
            )
            .presentationDetents([.fraction(0.35)])
            .presentationDragIndicator(.visible)
        }

    }
    private func handleCopyEmail() {

        EmailClipboardService.copy(draft)
        onComplete()
        dismiss()
    }

}
