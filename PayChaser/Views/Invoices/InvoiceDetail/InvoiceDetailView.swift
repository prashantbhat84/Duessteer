import Combine
import MessageUI
import SwiftData
import SwiftUI

struct InvoiceDetailView: View {
    @Bindable var invoice: Invoice
    @Binding var path: NavigationPath

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State var viewModel: EscalationViewModel
    @Query private var settings: [AppSettings]

    // MARK: - State Management

    @State private var showDeleteConfirm = false
    @State private var showPauseConfirm = false
    @State private var showCustomerReplyModal = false
    @State private var showMailComposer = false
    @State private var showEditSheet = false
    @State private var showEscalationSuccessToast = false
    @State private var draftExists = false

    init(invoice: Invoice, path: Binding<NavigationPath>) {
        self.invoice = invoice
        _path = path
        _viewModel = State(initialValue: EscalationViewModel(invoice: invoice))
    }

    let timer = Timer.publish(every: 5, on: .main, in: .common).autoconnect()

    private var recoveryState: RecoveryState? {
        viewModel.recoveryState
    }

    private var escalationButtonTitle: String {
        guard let recoveryState else { return "View Escalation" }
        if recoveryState.currentStage == .awaitingPayment {
            return "Start Escalation"
        }
        if let next = recoveryState.nextRecommendedStage {
            return "Continue \(next.displayName)"
        }
        return "View Escalation"
    }

    // MARK: - View Logic Properties (Fixes Compiler Timeout)

    private var showPausedBanner: Bool {
        invoice.isPaused && invoice.pauseReason == .dispute && invoice.paidAt == nil && invoice.deletedAt == nil
    }

    private var showEscalationDelayBanner: Bool {
        !(recoveryState?.canEscalate ?? false) &&
        !(recoveryState?.externalActionAvailable ?? false) &&
        invoice.paidAt == nil &&
        invoice.deletedAt == nil
    }

    private var showEscalationReadyBanner: Bool {
        guard let state = recoveryState else { return false }
        return state.canEscalate &&
               !state.externalActionAvailable &&
               invoice.lastAcknowledgedStage != state.nextRecommendedStage &&
               invoice.paidAt == nil &&
               invoice.deletedAt == nil
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            // LAYER 1: Main Content
            VStack(spacing: 0) {
                List {
                    Section {
                        if let recoveryState {
                            StatusHeaderView(invoice: invoice, state: recoveryState)
                        }
                    }

                    // Refactored logic banners
                    if showPausedBanner {
                        Section {
                            InvoiceInfoBanner(
                                title: "Escalation paused due to dispute",
                                subtitle: "No reminders will be sent until you resume."
                            )
                        }
                    } else if showEscalationDelayBanner {
                        Section {
                            InvoiceInfoBanner(
                                title: "Next escalation due \((recoveryState?.nextAvailableDate ?? Date()).formatted(.relative(presentation: .named)))",
                                subtitle: ""
                            )
                        }
                    } else if showEscalationReadyBanner, let state = recoveryState {
                        Section {
                            InvoiceInfoBanner(
                                title: "\(state.nextRecommendedStage?.displayName ?? "Next stage") is ready to send",
                                subtitle: ""
                            )
                        }
                    }

                    if showEscalationSuccessToast {
                        EmailSuccessBanner()
                    }

                    if draftExists {
                        EmailSavedBanner(onSendNow: { print("Send now tapped") })
                    }

                    // Escalation Action Section
                    Section {
                        if invoice.paidAt == nil, invoice.deletedAt == nil {
                            if let state = recoveryState, !state.externalActionAvailable {
                                if !invoice.isPaused && state.canEscalate {
                                    Button {
                                        if state.currentStage != .awaitingPayment {
                                            withAnimation(.spring()) { showCustomerReplyModal = true }
                                        } else {
                                            path.append(AppRoute.escalationLadder(invoice))
                                        }
                                    } label: {
                                        HStack {
                                            Label(escalationButtonTitle, systemImage: "paperplane.fill")
                                            Spacer()
                                            if !state.canEscalate {
                                                Image(systemName: "clock")
                                                    .foregroundColor(.secondary)
                                                    .font(.caption)
                                            }
                                        }
                                        .foregroundColor(state.canEscalate || state.currentStage == .awaitingPayment ? .accentColor : .secondary)
                                    }
                                    .disabled(state.currentStage != .awaitingPayment)
                                }
                            }

                            if let recoveryState, recoveryState.externalActionAvailable {
                                Button { handleExternalAction() } label: {
                                    Label("Proceed to External Action", systemImage: "arrow.right.circle.fill")
                                        .foregroundColor(.orange)
                                }
                            }
                        }

                        NavigationLink {
                            EscalationHistoryView(invoice: invoice)
                        } label: {
                            Label("Escalation History", systemImage: "clock.arrow.circlepath")
                        }
                    }

                    // Pause / Resume Section
                    if invoice.paidAt == nil && invoice.deletedAt == nil {
                        Section {
                            HStack {
                                Button {
                                    withAnimation(.spring()) { showPauseConfirm = true }
                                } label: {
                                    Label("Pause Escalation", systemImage: "pause.circle.fill")
                                        .foregroundColor(invoice.isPaused ? .gray : .blue)
                                }
                                .disabled(invoice.isPaused)

                                if let state = recoveryState,
                                   state.currentStage != .awaitingPayment
                                {
                                    Spacer()
                                    if invoice.requiresManualResume {
                                        Button {
                                            invoice.resumeEscalation()
                                            viewModel.refreshState()
                                        } label: {
                                            HStack(spacing: 4) {
                                                Image(systemName: "play.fill")
                                                Text("Resume")
                                            }
                                            .font(.subheadline.bold())
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(Color.blue)
                                            .cornerRadius(8)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }

                    // Standard Invoice Actions
                    Section {
                        if invoice.paidAt == nil && invoice.deletedAt == nil {
                            if let recoveryState, !recoveryState.externalActionAvailable {
                                Button("Edit Invoice") { showEditSheet = true }
                            }
                            Button("Mark as Paid") { markAsPaid() }
                            Button("Archive Invoice", role: .destructive) {
                                withAnimation(.spring()) {
                                    showDeleteConfirm = true
                                }
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .blur(radius: (showPauseConfirm || showCustomerReplyModal) ? 3 : 0)
            }

            // LAYER 2: Global Dimmed Overlay
            if showPauseConfirm || showCustomerReplyModal || showDeleteConfirm {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        withAnimation {
                            showPauseConfirm = false
                            showCustomerReplyModal = false
                        }
                    }
                    .zIndex(10)
            }

            // LAYER 3: Custom Modals
            Group {
                if showCustomerReplyModal {
                    customerReplyDialog
                        .zIndex(20)
                } else if showPauseConfirm {
                    VStack(spacing: 0) {
                        PauseEscalationView(isPresented: $showPauseConfirm, path: $path, canEscalate: recoveryState?.canEscalate ?? false, invoice: invoice)
                    }
                    .padding(25)
                    .zIndex(20)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                else if showDeleteConfirm {
                    if let recoveryState {
                        ArchiveConfirmationView(
                            isPresented: $showDeleteConfirm,
                            onConfirm: deleteInvoice,
                            invoice: invoice,
                            recoveryState: recoveryState
                        )
                        .zIndex(20)
                    }
                }
            }
        }
        .navigationTitle("Invoice #\(invoice.invoiceNumber)")
        .onAppear(perform: onAppearLogic)
        .onReceive(timer) { _ in viewModel.refreshState() }
        .sheet(isPresented: $showEditSheet) {
            EditInvoiceView(invoice: invoice)
        }
        .onChange(of: invoice) { viewModel.refreshState() }
        .onChange(of: showPauseConfirm) { _, newValue in
            if newValue == false {
                viewModel.refreshState()
            }
        }
    }

    // MARK: - Custom Dialog Components

    private var customerReplyDialog: some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                Image(systemName: "questionmark.bubble.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.blue)
                    .padding(.top, 10)

                Text("Check Client Response")
                    .font(.system(size: 20, weight: .bold, design: .rounded))

                Text("Has the client replied? If so, you should pause to review their response.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
            .padding(.vertical, 24)

            VStack(spacing: 12) {
                Button {
                    showCustomerReplyModal = false
                    path.append(AppRoute.escalationLadder(invoice))
                } label: {
                    Text("No reply, continue escalation")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.blue)
                        .cornerRadius(14)
                }
                
                Button {
                    showCustomerReplyModal = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        withAnimation(.spring()) { showPauseConfirm = true }
                    }
                } label: {
                    Text("Yes, review response")
                        .font(.headline)
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(14)
                }

                Button {
                    withAnimation { showCustomerReplyModal = false }
                } label: {
                    Text("Not now")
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
        .transition(.scale(scale: 0.9).combined(with: .opacity))
    }

    // MARK: - Logic Helpers

    private func onAppearLogic() {
        if invoice.lastEmailActionResult == .sent {
            showEscalationSuccessToast = true
            draftExists = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                withAnimation { showEscalationSuccessToast = false }
            }
        }
        if invoice.lastEmailActionResult == .saved {
            draftExists = true
        }
        if invoice.lastEmailActionResult != .saved {
            invoice.lastEmailActionResult = .idle
        }
        viewModel.refreshState()
        if let state = viewModel.recoveryState,
           state.canEscalate,
           invoice.lastAcknowledgedStage != state.nextRecommendedStage
        {
            invoice.lastAcknowledgedStage = state.nextRecommendedStage
            try? context.save()
        }
    }

    func handleExternalAction() { /* Logic for hand-off */ }

    func markAsPaid() {
        invoice.lastEmailActionResult = .idle
        draftExists = false
        invoice.markAsPaid()
        try? context.save()
        dismiss()
    }

    func deleteInvoice(reason: ArchiveCategory, note:String?) {
        invoice.lastEmailActionResult = .idle
        draftExists = false
        invoice.softDelete(reason:reason, note: note)
        try? context.save()
        dismiss()
    }
}

