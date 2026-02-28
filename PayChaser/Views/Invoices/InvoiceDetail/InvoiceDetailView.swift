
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
                return "Start Escalation"
            }

            if let next = recoveryState.nextRecommendedStage {
                return "Continue \(next.displayName)"
            }

            return "View Escalation"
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
                                systemImage: "paperplane.fill"
                            )
                        }
                    }
                    
                    // External Action CTA
                    if recoveryState.externalActionAvailable {
                        Button {
                            handleExternalAction()
                        } label: {
                            Label(
                                "Proceed to External Action",
                                systemImage: "exclamationmark.triangle.fill"
                            )
                        }
                    }
                    
                   
                    
                    NavigationLink {
                        EscalationHistoryView(invoice: invoice)
                    } label: {
                        Label(
                            "Escalation History",
                            systemImage: "clock.arrow.circlepath"
                        )
                    }
                }
            }
           
              
            
            // MARK: Actions
            
            Section {
                Button("Edit Invoice") {
                    showEditSheet = true
                }

                
                if invoice.paidAt == nil {
                    Button("Mark as Paid") {
                        markAsPaid()
                    }
                }
                
                Button("Delete Invoice", role: .destructive) {
                    showDeleteConfirm = true
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Invoice Details for \(invoice.clientName)")
        .navigationBarTitleDisplayMode(.inline)
        
        // Delete Confirmation
        .confirmationDialog(
            "Are you sure?",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Delete Invoice", role: .destructive) {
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

    
    // MARK: Mail Result
    
    func handleMailResult(_ result: MFMailComposeResult) {
        
        guard result == .sent else {
            return
        }
        
        completeEscalation()
    }
    
    // MARK: Escalation Completion
    
    func completeEscalation() {
        invoice.advanceEscalation()
        invoice.lastEscalationSentAt = Date()
        try? context.save()
    }
    
    // MARK: External Action
    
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
        context.delete(invoice)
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
