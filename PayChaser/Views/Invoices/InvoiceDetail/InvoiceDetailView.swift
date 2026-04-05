import Combine
import MessageUI
import SwiftData
import SwiftUI

struct InvoiceDetailView: View {
    @Bindable var invoice: Invoice
    @Binding var path: NavigationPath

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    // Fix: Added a default init to prevent errors in InvoiceListView
//    @State var viewModel: EscalationViewModel
    @State var viewModel: EscalationViewModel
    @Query private var settings: [AppSettings]

    @State private var showDeleteConfirm = false
    @State private var showPauseConfirm = false
    @State private var showMailComposer = false
    @State private var pendingEscalation: EscalationStage?
    @State private var showEditSheet = false
    @State private var showInterventionModal = false
    @State private var showEscalationSuccessToast = false
    @State private var draftExists = false

    init(invoice: Invoice, path: Binding<NavigationPath>) {
        self.invoice = invoice
        _path = path
        _viewModel = State(initialValue: EscalationViewModel(invoice: invoice))
    }

    let timer = Timer.publish(every: 5, on: .main, in: .common).autoconnect()

    /// Use the engine directly to ensure consistency with the List view
    private var recoveryState: RecoveryState? {
        viewModel.recoveryState
    }

    private var escalationButtonTitle: String {
        guard let recoveryState else {
            return StaticContent.InvoiceDetail.viewEscalation
        }
        if recoveryState.currentStage == .awaitingPayment {
            return StaticContent.InvoiceDetail.startEscalation
        }
        if let next = recoveryState.nextRecommendedStage {
            return "\(StaticContent.InvoiceDetail.continueEscalation) \(next.displayName)"
        }
        return StaticContent.InvoiceDetail.viewEscalation
    }

    var body: some View {
        ZStack {
            List {
                Section {
                    if let recoveryState {
                        StatusHeaderView(invoice: invoice, state: recoveryState)
                    }
                }
                if showEscalationSuccessToast {
                    EmailSuccessBanner()
                }
                if draftExists{
                    EmailSavedBanner(onSendNow:{
                        print("Send now tapped")
                    })
                }
                Section {
                    if invoice.paidAt == nil, invoice.deletedAt == nil {
                        if let state = recoveryState, !state.externalActionAvailable {
                            Button {
                                path.append(AppRoute.escalationLadder(invoice))
                            } label: {
                                HStack {
                                    Label(escalationButtonTitle, systemImage: StaticContent.InvoiceDetail.escalationButtonTitleIcon)
                                    Spacer()

                                    if !state.canEscalate {
                                        Image(systemName: "clock")
                                            .foregroundColor(.secondary)
                                            .font(.caption)
                                    }
                                }
                                .foregroundColor(state.canEscalate || state.currentStage == .awaitingPayment ? .accentColor : .secondary)
                            }
                            .disabled(!state.canEscalate && state.currentStage != .awaitingPayment)
                        }

                        if let recoveryState, recoveryState.externalActionAvailable {
                            Button { handleExternalAction() } label: {
                                Label(StaticContent.InvoiceDetail.proceedToExternalAction, systemImage: StaticContent.InvoiceDetail.proceedToExternalActionIcon)
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                    NavigationLink {
                        EscalationHistoryView(invoice: invoice)
                    } label: {
                        Label(StaticContent.InvoiceDetail.escalationHistory, systemImage: StaticContent.InvoiceDetail.escalationHistoryIcon)
                    }
                }
                Section {
                    // pause escalation.
                    Button {
                        showPauseConfirm = true
                    } label: {
                        Label(StaticContent.InvoiceDetail.pauseEscalationButtonTitle, systemImage: "pause.circle.fill")
                            .foregroundColor(.blue)
                    }
                }

                Section {
                    if invoice.paidAt == nil && invoice.deletedAt == nil {
                        if let recoveryState,!recoveryState.externalActionAvailable {
                            Button(StaticContent.InvoiceDetail.editInvoice) { showEditSheet = true }
                        }

                        Button(StaticContent.InvoiceList.markAsPaidButton) { markAsPaid() }

                        Button(StaticContent.InvoiceList.archiveInvoiceButton, role: .destructive) { showDeleteConfirm = true }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("\(StaticContent.InvoiceDetail.invoiceNumber) \(invoice.invoiceNumber)")
            .disabled(showPauseConfirm) // Prevents clicking the list while dialog is open
            .blur(radius: showPauseConfirm ? 3 : 0) // Aesthetic touch
            .onAppear {
                if invoice.lastEmailActionResult == .cancelled {
                    showInterventionModal = true
                }
                if invoice.lastEmailActionResult == .sent {
                    showEscalationSuccessToast = true
                    draftExists = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                        withAnimation {
                            showEscalationSuccessToast = false
                        }
                    }
                }
                if invoice.lastEmailActionResult == .saved {
                    draftExists = true
                    
                }
                if invoice.lastEmailActionResult == .failed {}

                if(invoice.lastEmailActionResult != .saved){
                    invoice.lastEmailActionResult = .idle
                    
                }
                
                viewModel.refreshState()
            }
            .onReceive(timer) { _ in
                viewModel.refreshState()
            }
            .confirmationDialog(StaticContent.InvoiceDetail.areYouSure, isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                Button(StaticContent.InvoiceList.archiveInvoiceButton, role: .destructive) { deleteInvoice() }
            }

            .sheet(isPresented: $showEditSheet) {
                EditInvoiceView(invoice: invoice)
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
                        }
                    },
                    onSkip: {
                        withAnimation(.spring()) {
                            showInterventionModal = false
                        }

                        // Action: User accepts not sending, stay on detail
                    }
                )
                .transition(.scale(scale: 0.9).combined(with: .opacity))
            }

            if showPauseConfirm {
                // Dimmed background
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation { showPauseConfirm = false }
                    }

                // Centered Dialog
                VStack(spacing: 20) {
                    PauseEscalationView(isPresented: $showPauseConfirm, invoice: invoice)
                }
                .padding(25)
                .zIndex(1) // Ensures it sits above the background
            }
        }
        .onChange(of: invoice) { _ in
            viewModel.refreshState()
        }
    }

    // MARK: - Missing Helper Methods (Fixed Scope)

    func handleExternalAction() {
        // Logic for handing off to collections
    }

    func markAsPaid() {
        invoice.markAsPaid()
        try? context.save()
        dismiss()
    }

    func deleteInvoice() {
        invoice.softDelete()
        try? context.save()
        dismiss()
    }

    // }
}
