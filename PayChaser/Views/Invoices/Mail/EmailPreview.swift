//import SwiftUI
//import MessageUI
//
//struct EmailPreviewView: View {
//    @State private var showToast: Bool = false
//    @State private var showBottomSheet = false
//    @Environment(\.dismiss) private var dismiss
//    @Environment(\.modelContext) private var context
//    let invoice: Invoice
//    var onComplete: () -> Void
//    @Binding var path: NavigationPath
//    @State private var viewModel: EscalationViewModel
//    
//    // New states for Mail logic
//        @State private var showMailSheet = false
//        @State private var showMailError = false
//
//    init(invoice: Invoice, path: Binding<NavigationPath>, onComplete: @escaping () -> Void) {
//        self.invoice = invoice
//        _path = path
//        self.onComplete = onComplete
//        _viewModel = State(initialValue: EscalationViewModel(invoice: invoice))
//    }
//
//    private var invoiceIDText: String {
//        "ID: #\(viewModel.invoice.invoiceNumber)"
//    }
//
//    private var amountText: String {
//        String(format: "Amount: %.2f", viewModel.invoice.amount)
//    }
//
//    private var daysOverdueText: String {
//        if let days = viewModel.recoveryState?.daysOverdue {
//            return "Status: \(days) days overdue"
//        } else {
//            return "Status: unknown days overdue"
//        }
//    }
//
//    private let typeText: String = "Type: Firm Reminder"
//
//    private var subject: String {
//        "Payment reminder for invoice #\(viewModel.invoice.invoiceNumber)"
//    }
//
//    private let emailBody = """
//    Dear [Client Name],
//
//    This is a follow-up reminder regarding the unpaid invoice #20095678 for ₹56,779.00. Our records show this payment is now 76 days past due.
//
//    Prompt payment is necessary for the continuation of services. Please prioritize this payment or let us know if you have any questions.
//
//    Thank you for your prompt attention to this matter.
//
//    Best regards,
//    [Your Name]
//    """
//
//    var body: some View {
//        ZStack {
//            VStack(spacing: 0) {
//                // Metadata Header
//                VStack(alignment: .leading, spacing: 4) {
//                    HStack {
//                        Text(invoiceIDText)
//                        Text("•")
//                        Text(amountText)
//                        Text("•")
//                    }
//                    HStack {
//                        Text(daysOverdueText)
//                        Text("•")
//                        Text(typeText)
//                    }
//                }
//                .font(.system(size: 14))
//                .foregroundColor(.secondary)
//                .frame(maxWidth: .infinity, alignment: .leading)
//                .padding()
//                .background(Color(UIColor.systemGray6).opacity(0.5))
//
//                Divider()
//
//                ScrollView {
//                    VStack(alignment: .leading, spacing: 18) {
//                        VStack(alignment: .leading, spacing: 2) {
//                            Text("you@yourapp.com")
//                            Text("to client@email.com")
//                            Text(subject)
//                                .bold()
//                                .padding(.top, 4)
//                        }
//                        .font(.system(size: 17))
//
//                        Divider()
//
//                        Text(emailBody)
//                            .font(.system(size: 17))
//                            .lineSpacing(4)
//                    }
//                    .padding()
//                }
//
//                // Footer Buttons
//                VStack(spacing: 12) {
//                    Divider()
//
//                    Text("This email is ready to send. You can edit before sending.")
//                        .font(.system(size: 14))
//                        .foregroundColor(.primary)
//
//                    Button {
//                        if MFMailComposeViewController.canSendMail() {
//                            showMailSheet = true
//                        } else {
//                            showMailError = true
//                        
//                        }; {
//                        Text("Send via Email App")
//                            .font(.headline)
//                            .foregroundColor(.white)
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                            .background(Color.black)
//                            .cornerRadius(8)
//                    }
//
//                    Button(action: { copyToClipboard() }) {
//                        Text("Copy Email")
//                            .font(.system(size: 16, weight: .medium))
//                            .foregroundColor(.secondary)
//                    }
//                    .padding(.bottom, 10)
//                }
//                .padding(.horizontal)
//                .background(Color.white)
//            }
//
//            // Toast Overlay (Visible for 10 seconds)
//            if showToast {
//                VStack {
//                    Spacer()
//                    HStack(spacing: 10) {
//                        Text("Email Copied.\n(Includes both subject and body)")
//                    }
//                    .font(.subheadline)
//                    .foregroundColor(.white)
//                    .padding(.vertical, 14)
//                    .padding(.horizontal, 24)
//                    .background(Color.black.opacity(0.9))
//                    .cornerRadius(30)
//                    .shadow(radius: 10)
//                    .transition(.asymmetric(
//                        insertion: .move(edge: .bottom).combined(with: .opacity),
//                        removal: .opacity
//                    ))
//                }
//                .padding(.bottom, 120)
//                .zIndex(1)
//            }
//        }
//        .navigationTitle("Email Preview")
//        .navigationBarTitleDisplayMode(.inline)
//        .sheet(isPresented: $showBottomSheet) {
//            ConfirmEmailSentActionView(
//                onMarkAsSent: {
//                    print("marked as sent")
//                    print(path.count)
//                    print(path)
//                    showBottomSheet = false
//                    dismiss()
//                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
//                        onComplete()
//                    }
//
//                },
//                onCancel: {
//                    showBottomSheet = false
//                }
//            )
//            .presentationDetents([.fraction(0.35)])
//            .presentationDragIndicator(.visible)
//        }
//    }
//
//    private func copyToClipboard() {
//        let fullContent = "Subject: \(subject)\n\n\(emailBody)"
//        UIPasteboard.general.string = fullContent
//
//        // Add a gentle "Success" vibration
//        let generator = UINotificationFeedbackGenerator()
//        generator.notificationOccurred(.success)
//
//        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
//            showToast = true
//        }
//
//        // Toast visible ~2.5s, then show bottom sheet after 1.5s
//        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
//            withAnimation {
//                showToast = false
//            }
//            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
//                showBottomSheet = true
//            }
//        }
//    }
//}


import SwiftUI
import MessageUI

struct EmailPreviewView: View {
    @State private var showToast: Bool = false
    @State private var showBottomSheet = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let invoice: Invoice
    var onComplete: () -> Void
    @Binding var path: NavigationPath
    @State private var viewModel: EscalationViewModel
    
    // New states for Mail logic
    @State private var showMailSheet = false
    @State private var showMailError = false

    init(invoice: Invoice, path: Binding<NavigationPath>, onComplete: @escaping () -> Void) {
        self.invoice = invoice
        _path = path
        self.onComplete = onComplete
        _viewModel = State(initialValue: EscalationViewModel(invoice: invoice))
    }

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
                            Text("prashantbhat84@gmail.com")
                            Text("to rohidasvbhat@gmail.com")
                            Text(subject)
                                .bold()
                                .padding(.top, 4)
                        }
                        .font(.system(size: 17))

                        Divider()

                        Text(emailBody)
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

                    Button(action: { copyToClipboard() }) {
                        Text("Copy Email")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .padding(.bottom, 10)
                }
                .padding(.horizontal)
                .background(Color.white)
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
        // Native Mail Sheet
        .sheet(isPresented: $showMailSheet) {
            MailView(subject: subject, body: emailBody, to: "client@email.com", isShowing: $showMailSheet)
        }
        // Error Alert
        .alert("Email Not Configured", isPresented: $showMailError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Please configure a mail account in iOS Settings to send emails.")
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
                    showBottomSheet = false
                }
            )
            .presentationDetents([.fraction(0.35)])
            .presentationDragIndicator(.visible)
        }
    }

    private func copyToClipboard() {
        let fullContent = "Subject: \(subject)\n\n\(emailBody)"
        UIPasteboard.general.string = fullContent

        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            showToast = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation {
                showToast = false
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                showBottomSheet = true
            }
        }
    }
}


