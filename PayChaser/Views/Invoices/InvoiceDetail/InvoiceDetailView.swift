import SwiftUI
import SwiftData
import MessageUI

struct InvoiceDetailView: View {
    
    @Bindable var invoice: Invoice
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    private let engine = RecoveryEngine()
    
    @State private var showDeleteConfirm = false
    @State private var showMailComposer = false
    @State private var pendingEscalation: EscalationStage?
    @State private var showEditSheet = false

    @Query private var settings: [AppSettings]
    
    // MARK: - Derived Recovery State
    
    private var recoveryState: RecoveryState {
        // This ensures the UI is always a reflection of the latest engine rules
        engine.evaluate(invoice: invoice)
    }
    
    private var escalationButtonTitle: String {
        if recoveryState.currentStage == .awaitingPayment {
            return StaticContent.InvoiceDetail.startEscalation
        }

        if let next = recoveryState.nextRecommendedStage {
            return "\(StaticContent.InvoiceDetail.continueEscalation) \(next.displayName)"
        }

        return StaticContent.InvoiceDetail.viewEscalation
    }
    
    // MARK: - Body
    
    var body: some View {
        List {
            
            // MARK: Status Header
            Section {
                StatusHeaderView(
                    invoice: invoice,
                    state: recoveryState
                )
            }
            
            // MARK: Escalation Section
            Section {
                if invoice.paidAt == nil {
                    
                    // Escalation CTA
                    // FIX: We show the button if canEscalate is true OR if we just want to view the ladder
                    if let next = recoveryState.nextRecommendedStage {
                        NavigationLink {
                            EscalationLadderView(invoice: invoice)
                        } label: {
                            HStack {
                                Label(
                                    escalationButtonTitle,
                                    systemImage: StaticContent.InvoiceDetail.escalationButtonTitleIcon
                                )
                                Spacer()
                                if !recoveryState.canEscalate {
                                    Image(systemName: "clock")
                                        .foregroundColor(.secondary)
                                        .font(.caption)
                                }
                            }
                        }
                        .disabled(!recoveryState.canEscalate && recoveryState.currentStage != .awaitingPayment)
                    }
                    
                    // External Action CTA
                    if recoveryState.externalActionAvailable {
                        Button {
                            handleExternalAction()
                        } label: {
                            Label(
                                StaticContent.InvoiceDetail.proceedToExternalAction,
                                systemImage: StaticContent.InvoiceDetail.proceedToExternalActionIcon
                            )
                            .foregroundColor(.orange)
                        }
                    }
                    
                    NavigationLink {
                        EscalationHistoryView(invoice: invoice)
                    } label: {
                        Label(
                            StaticContent.InvoiceDetail.escalationHistory,
                            systemImage: StaticContent.InvoiceDetail.escalationHistoryIcon
                        )
                    }
                }
            }
            
            // MARK: Actions
            Section {
                Button(StaticContent.InvoiceDetail.editInvoice) {
                    showEditSheet = true
                }

                if invoice.paidAt == nil {
                    Button(StaticContent.InvoiceList.markAsPaidButton) {
                        markAsPaid()
                    }
                }
                
                Button(StaticContent.InvoiceList.archiveInvoiceButton, role: .destructive) {
                    showDeleteConfirm = true
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("\(StaticContent.InvoiceDetail.invoiceDetailsTitle) \(invoice.clientName)")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            StaticContent.InvoiceDetail.areYouSure,
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button(StaticContent.InvoiceList.archiveInvoiceButton, role: .destructive) {
                deleteInvoice()
            }
        }
        .sheet(isPresented: $showMailComposer) {
            if let stage = pendingEscalation {
                MailComposerView(
                    recipient: invoice.clientEmail,
                    subject: emailSubject(for: stage),
                   body: emailBody(for: stage)
                ) { result in
                    handleMailResult(result)
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            EditInvoiceView(invoice: invoice)
        }
    }
}

// MARK: - Private Logic

private extension InvoiceDetailView {
    
    func sendReminder(for stage: EscalationStage) {
        guard !invoice.clientEmail.isEmpty else { return }
        pendingEscalation = stage
        
        if MFMailComposeViewController.canSendMail() {
            showMailComposer = true
        }
    }

    func handleMailResult(_ result: MFMailComposeResult) {
        if result == .sent {
            completeEscalation()
        }
    }
    
    func completeEscalation() {
        // FIX: Now requires the 'next' stage from the recovery state
        if let next = recoveryState.nextRecommendedStage {
            invoice.advanceEscalation(to: next)
            try? context.save()
        }
    }
    
    func handleExternalAction() {
        // Logic for handing off to collections or legal
    }
    
    func markAsPaid() {
        invoice.paidAt = Date()
        try? context.save()
        dismiss()
    }
    
    func deleteInvoice() {
        invoice.softDelete()
        try? context.save()
        dismiss()
    }
    
    func emailSubject(for stage: EscalationStage) -> String {
        "Reminder: Invoice \(invoice.invoiceNumber)"
    }
    
    func emailBody(for stage: EscalationStage) -> String {
        let sender = settings.first?.senderName ?? "Accounts Department"
        return """
        Hi \(invoice.clientName),

        This is a \(stage.displayName.lowercased()) regarding invoice \(invoice.invoiceNumber).

        Amount Due: \(invoice.formattedAmount)
        Due Date: \(invoice.dueDate.formatted(date: .abbreviated, time: .omitted))

        Please arrange payment at your earliest convenience.

        Regards,
        \(sender)
        """
    }
}
