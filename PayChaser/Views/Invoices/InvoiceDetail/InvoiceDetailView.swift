import SwiftUI
import SwiftData
import MessageUI

struct InvoiceDetailView: View {
    
    @Bindable var invoice: Invoice
    @Environment(\.dismiss) private var dismiss

    
    private let engine = RecoveryEngine()
    
    
    
    @State private var showEscalationConfirm = false
    @State private var pendingEscalation: EscalationStage?
    @State private var showDeleteConfirm = false
    @State private var showMailComposer = false
    @State private var showPreviewSheet = false
    @Query private var settings: [AppSettings]

    
    private var recoveryState: RecoveryState {
        engine.evaluate(invoice: invoice)
    }
    var body: some View {
        List {
            
            Section {
                StatusHeaderView(
                    invoice: invoice,
                    state: recoveryState
                )
            }
            if invoice.paidAt == nil {
                    Section {
                
                if let next = recoveryState.nextRecommendedStage,
                   recoveryState.canEscalate {
                    
                    Button {
                        sendReminder(for: next)

                    } label: {
                        Label(
                            "Send \(next.displayName)",
                            systemImage: "paperplane.fill"
                        )
                    }
                }
                
                NavigationLink {
                    EscalationLadderView(
                        currentStage: recoveryState.currentStage
                    )
                } label: {
                    Label("Escalation Progress", systemImage: "list.number")
                }
                
                NavigationLink {
                    EscalationHistoryView(invoice: invoice)
                } label: {
                    Label("Escalation History", systemImage: "clock.arrow.circlepath")
                }
            }
            }
        
            
            Section {
                if invoice.paidAt == nil {
                    Button("Mark as Paid") {
                        invoice.paidAt = Date()
                        dismiss()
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

        
    }



    
    // MARK: - Escalation
    
    private func handleEscalationTap(_ stage: EscalationStage) {
        pendingEscalation = stage
        showEscalationConfirm = true
    }
    
    private func performEscalation(to stage: EscalationStage) {
        invoice.escalationStage = stage
        invoice.lastEscalationSentAt = Date()
    }
   
    private func sendReminder(for stage: EscalationStage) {
        
        let email = invoice.clientEmail
        
        guard email.isEmpty else {
            
            pendingEscalation = stage
            showPreviewSheet = true
            return
        }
        
        pendingEscalation = stage
        
        if MFMailComposeViewController.canSendMail() {
            showMailComposer = true
        } else {
            showPreviewSheet = true
        }
    }


}

