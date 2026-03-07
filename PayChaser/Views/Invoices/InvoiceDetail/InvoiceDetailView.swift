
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
                    if recoveryState.canEscalate,
                       let next = recoveryState.nextRecommendedStage {
                      
                       
                        NavigationLink {
                            EscalationLadderView(invoice: invoice)
                        } label: {
                            Label(
                                escalationButtonTitle,
                                systemImage: StaticContent.InvoiceDetail.escalationButtonTitleIcon
                            )
                        }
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
        
        // Delete Confirmation
        .confirmationDialog(
            StaticContent.InvoiceDetail.areYouSure,
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button(StaticContent.InvoiceList.archiveInvoiceButton, role: .destructive) {
                deleteInvoice()
            }
        }
        
        // Mail Composer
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
    
    // MARK: Send Reminder
    
    func sendReminder(for stage: EscalationStage) {
        guard !invoice.clientEmail.isEmpty else {
            print("Client email missing")
            return
        }
        
        pendingEscalation = stage
        
        if MFMailComposeViewController.canSendMail() {
            showMailComposer = true
        } else {
            print("Mail services unavailable on this device")
        }
    }

    
    // // MARK: Mail Result
    
    func handleMailResult(_ result: MFMailComposeResult) {
        
        guard result == .sent else {
            return
        }
        
        completeEscalation()
    }
    
    // // MARK: Escalation Completion
    
    func completeEscalation() {
        invoice.advanceEscalation()
        invoice.lastEscalationSentAt = Date()
        try? context.save()
    }
    
    // // MARK: External Action
    
    func handleExternalAction() {
        // Phase 1 placeholder
    }
    
    // MARK: Mark Paid
    
    func markAsPaid() {
        invoice.paidAt = Date()
        try? context.save()
        dismiss()
    }
    
    // MARK: Delete
    
    func deleteInvoice() {
        invoice.softDelete()
        try? context.save()
        dismiss()
    }
    
    // MARK: Email Content
    
    func emailSubject(for stage: EscalationStage) -> String {
        "Reminder: Invoice \(invoice.invoiceNumber)"
    }
    
    func emailBody(for stage: EscalationStage) -> String {
        """
        Hi \(invoice.clientName),

        This is a \(stage.displayName.lowercased()) regarding invoice \(invoice.invoiceNumber).

        Amount Due: ₹\(invoice.amount)
        Due Date: \(invoice.dueDate.formatted(date: .abbreviated, time: .omitted))

        Please arrange payment at your earliest convenience.

        Regards,
        \(settings.first?.senderName ?? "Your Name")
        """
    }
}
