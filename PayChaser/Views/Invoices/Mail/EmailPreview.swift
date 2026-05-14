import MessageUI
import SwiftUI
import SwiftData
struct EmailPreviewView: View {
    @Query private var settings: [UserSettings]
    @State private var showToast: Bool = false
    @State private var showBottomSheet = false
    @State private var showInterventionModal = false
    @State private var showFailureModal = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let invoice: Invoice
    let draft : EmailDraft
    var onComplete: () -> Void
    var onEscalationSuccess: () -> Void
    var onExitToDetail: () -> Void

    @Binding var path: NavigationPath
    @StateObject private var viewModel: EscalationViewModel

    // New states for Mail logic
    @State private var showMailSheet = false
    @State private var showMailError = false

    init(invoice: Invoice, draft: EmailDraft, path: Binding<NavigationPath>, onComplete: @escaping () -> Void, onEscalationSuccess: @escaping () -> Void, onExitToDetail: @escaping () -> Void) {
        self.invoice = invoice
        self.draft = draft
        _path = path
        self.onComplete = onComplete
        self.onEscalationSuccess = onEscalationSuccess
        self.onExitToDetail = onExitToDetail
        
        
//        _viewModel = StateObject(wrappedValue: EscalationViewModel(invoice: invoice, context: ModelContext(try! ModelContainer(for: Invoice.self))))
        
        _viewModel = StateObject(wrappedValue: EscalationViewModel(invoice: invoice))
    }
//    private var email: EmailContent? {
//        viewModel.buildEmail(context: context)
//    
//    }

    private var invoiceIDText: String {
        "ID: #\(viewModel.invoice.invoiceNumber)"
    }

    private var amountText: String {
        String(format: "Amount: %.2f", viewModel.invoice.amount)
    }

    private var daysOverdueText: String {
        if let days = viewModel.recoveryState?.daysOverdue {
            return "Status: \(days) days overdue"
        } else {
            return "Status: unknown days overdue"
        }
    }

    private let typeText: String = "Type: Firm Reminder"

    private var subject: String {
        "Payment reminder for invoice #\(viewModel.invoice.invoiceNumber)"
    }

    private let emailBody = """
    Dear [Client Name],

    This is a follow-up reminder regarding the unpaid invoice #20095678 for ₹56,779.00. Our records show this payment is now 76 days past due.

    Prompt payment is necessary for the continuation of services. Please prioritize this payment or let us know if you have any questions.

    Thank you for your prompt attention to this matter.

    Best regards,
    [Your Name]
    """

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // Metadata Header
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(invoiceIDText)
                        Text("•")
                        Text(amountText)
                        Text("•")
                    }
                    HStack {
                        Text(daysOverdueText)
                        Text("•")
                        Text(typeText)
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
                            Text(" Sending To:  \(invoice.clientEmail) ")
                                

                            Text(draft.subject)
                                .bold()
                                .padding(.top, 4)
                        }
                        .font(.system(size: 17))
                        
                        Divider()
                        
                        //                        Text(emailBody)
                        Text(draft.body)
                            .font(.system(size: 17))
                            .lineSpacing(4)
                    }
                    .padding()
                }
                
                // Footer Buttons
                VStack(spacing: 12) {
                    Divider()
                    
                    Text("This email is ready to send. You can edit before sending.")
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
                        Text("Send via Email App")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.black)
                            .cornerRadius(8)
                    }
                    
                    Button(action: { handleCopyEmail() }) {
                        Text("Copy Email")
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
                        Text("Email Copied.\n(Includes both subject and body)")
                    }
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .padding(.vertical, 14)
                    .padding(.horizontal, 24)
                    .background(Color.black.opacity(0.9))
                    .cornerRadius(30)
                    .shadow(radius: 10)
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity),
                        removal: .opacity
                    ))
                }
                .padding(.bottom, 120)
                .zIndex(1)
            }
        }
        .navigationTitle("Email Preview")
        .navigationBarTitleDisplayMode(.inline)
        // Error Alert
        .alert("Email not available", isPresented: $showMailError) {
            Button("Copy Email", role: .cancel) {
//                copyToClipboard()
               handleCopyEmail()
            }
        } message: {
            Text("Mail is not set up on this device. You can copy the email and send it manually.")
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

        withAnimation(.spring()) {
            showToast = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            showBottomSheet = true
        }
    }

//    private func copyToClipboard() {
//        let fullContent = "Subject: \(email?.subject ?? subject)\n\n\(email?.body ?? emailBody)"
//        UIPasteboard.general.string = fullContent
//
//        let generator = UINotificationFeedbackGenerator()
//        generator.notificationOccurred(.success)
//
//        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
//            showToast = true
//        }
//
//        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
//            withAnimation {
//                showToast = false
//            }
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
//                showBottomSheet = true
//            }
//        }
//    }
}

