import Combine
import MessageUI
import StoreKit
import SwiftData
import SwiftUI
import UserNotifications

struct InvoiceDetailView: View {
    @Bindable var invoice: Invoice
    @Binding var path: NavigationPath

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.requestReview) private var requestReview
    @Environment(SubscriptionManager.self)
    private var subscriptionManager
    @Environment(AppConfigViewModel.self)
    private var appConfig
    @Environment(UserViewModel.self)
    private var userViewModel
    @State private var showMarkAsPaidConfirmation = false
    @State private var viewModel: EscalationViewModel? = nil
    @State private var draft: EmailDraft?

    // MARK: - State Management

    @State private var showDeleteConfirm = false
    @State private var showPauseConfirm = false
    @State private var showCustomerReplyModal = false
    @State private var showMailComposer = false
    @State private var showEscalationSuccessToast = false
    @State private var draftExists = false
    @State private var showResolveModal = false
    @State private var showPaywall = false
    // for debugging not to be committed
    @State private var pendingNotificationLines: [String] = []
    @State private var showNotificationOverlay = false

    init(invoice: Invoice, path: Binding<NavigationPath>) {
        self.invoice = invoice
        _path = path
        // Evaluate via RecoveryEngine against Date() up front so the
        // recovery state (and the escalation CTA derived from it) is
        // correct on the very first frame, not after onAppear.
        _viewModel = State(
            initialValue: EscalationViewModel(invoice: invoice)
        )
    }

    let timer = Timer.publish(every: 5, on: .main, in: .common).autoconnect()

    private var recoveryState: RecoveryState? {
        viewModel?.recoveryState
    }

    private var escalationButtonTitle: String {
        guard let recoveryState else {
            return StaticContent.InvoiceDetail.viewEscalation
        }
        if recoveryState.currentStage == .awaitingPayment {
            return StaticContent.InvoiceDetail.startEscalationTitle
        }
        if let next = recoveryState.nextRecommendedStage {
            return
                "\(StaticContent.InvoiceDetail.continueEscalation) \(next.displayName)"
        }
        return StaticContent.InvoiceDetail.viewEscalation
    }

    // MARK: - View Logic Properties (Fixes Compiler Timeout)

    private var showPausedBanner: Bool {
        invoice.isPaused && invoice.pauseReason == .dispute
            && invoice.paidAt == nil && invoice.deletedAt == nil
    }

    private var showEscalationDelayBanner: Bool {
        guard let state = recoveryState else { return false }

        return isActiveInvoice
            && !invoice.isPaused
            && state.daysOverdue > 0
            && !state.canEscalate
            && !state.externalActionAvailable
            && state.nextAvailableDate != nil
    }

    private var escalationDelayBannerTitle: String {
        if isInFormalDemandCooldown {
            return StaticContent.InvoiceDetail.externalRecoveryAfterDeadline
        }
        let nextDate = recoveryState?.nextAvailableDate ?? Date()
        let days = Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: Date()),
            to: Calendar.current.startOfDay(for: nextDate)
        ).day ?? 0
        return StaticContent.InvoiceDetail.nextEscalationDueInDays(days: days)
    }

    private var showExternalActionBanner: Bool {
        guard let state = recoveryState else { return false }
        return isActiveInvoice && !invoice.isPaused
            && state.externalActionAvailable
    }

    private var showEscalationReadyBanner: Bool {
        guard let state = recoveryState else { return false }
        return state.canEscalate && !state.externalActionAvailable
            && invoice.lastAcknowledgedStage != state.nextRecommendedStage
            && invoice.paidAt == nil && invoice.deletedAt == nil
    }

    private var isActiveInvoice: Bool {
        invoice.paidAt == nil && invoice.deletedAt == nil
    }

    private var canShowEscalateButton: Bool {
        guard let state = recoveryState else { return false }
        return isActiveInvoice && !invoice.isPaused
            && !state.externalActionAvailable
            && (state.canEscalate || state.currentStage == .awaitingPayment)
            && state.status != .waiting
    }

    private var canPauseEscalation: Bool {
        let awaiting = recoveryState?.currentStage == .awaitingPayment
        return isActiveInvoice && !invoice.isPaused && !awaiting
    }

    private var isInFormalDemandCooldown: Bool {
        recoveryState?.currentStage == .formalDemandLetter
            && invoice.formalDemandSentAt != nil
            && !(recoveryState?.externalActionAvailable ?? false)
    }

    private var displayAppName: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName")
            as? String) ?? StaticContent.AddInvoice.fallbackAppName
    }

    /// for debugging not to be committed
//    private func loadPendingNotifications() {
//        UNUserNotificationCenter.current()
//            .getPendingNotificationRequests { requests in
//                let invoiceRequests = requests.filter {
//                    $0.identifier.hasPrefix(invoice.id.uuidString)
//                }
//
//                let lines = invoiceRequests.map { request in
//                    var triggerText = StaticContent.unknown
//
//                    if let trigger = request.trigger
//                        as? UNCalendarNotificationTrigger
//                    {
//                        if let nextTriggerDate = trigger.nextTriggerDate() {
//                            triggerText = nextTriggerDate.formatted(
//                                date: .abbreviated,
//                                time: .shortened
//                            )
//                        }
//                    }
//
//                    return """
//                    \(request.identifier)
//                    \(request.content.title)
//                    \(triggerText)
//                    """
//                }
//
//                DispatchQueue.main.async {
//                    pendingNotificationLines = lines
//
//                    showNotificationOverlay = true
//
//                    DispatchQueue.main.asyncAfter(
//                        deadline: .now() + 5
//
//                    ) {
//                        showNotificationOverlay = false
//                    }
//                }
//            }
//    }

    // MARK: - Body

    var body: some View {
        ZStack {
            mainContent
            if overlayIsVisible { dimmedOverlay }
            modalsLayer
        }
        .navigationTitle(StaticContent.InvoiceDetail.invoiceDetailsTitle)
        .onAppear(perform: onAppearLogic)
        .onReceive(timer) { _ in
            refreshStateAndReconcilePromise()
        }
        .sheet(isPresented: $showResolveModal) {
            ResolveDisputeModal(onComplete: onModalComplete)
        }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallView {
                invoice.escalationUnlocked = true
                try? context.save()
            }
        }
        .sheet(item: $draft) { draftItem in
            EmailPreviewView(
                invoice: invoice,
                draft: draftItem,
                path: $path,

                onComplete: {
                    viewModel?.performEscalation(context: context) {}
                },

                onEscalationSuccess: {
                    viewModel?.performEscalation(context: context) {}
                    draftExists = false
                    self.draft = nil
                    showSuccessBanner()
                },

                onExitToDetail: {
                    self.draft = nil
                }
            )
        }
        .sheet(isPresented: $showMarkAsPaidConfirmation) {
            MarkAsPaidConfirmationView(invoice: invoice) {
                markAsPaid()
            }
            .presentationDetents([.height(420)])
            .presentationDragIndicator(.hidden)
        }
        .onChange(of: invoice) { refreshStateAndReconcilePromise() }
        .onChange(of: scenePhase) { _, newPhase in
            // Reconcile the moment the app returns to the foreground —
            // don't leave a stale pause/CTA on screen for up to 5s
            // waiting on the periodic timer tick.
            guard newPhase == .active else { return }
            refreshStateAndReconcilePromise()
        }
        .onChange(of: showPauseConfirm) { _, newValue in
            if newValue == false { viewModel?.refreshState() }
        }
//        .toolbar {
//            Button("🔔") {
//                loadPendingNotifications()
//            }
//        }
        .overlay(alignment: .top) {
            if showNotificationOverlay {
                VStack(alignment: .leading, spacing: 8) {
                    Text("🔔 Pending Notifications")
                        .font(.headline)

                    if pendingNotificationLines.isEmpty {
                        Text("No pending notifications")
                            .font(.caption)

                    } else {
                        ForEach(
                            pendingNotificationLines,
                            id: \.self
                        ) { line in
                            Text(line)
                                .font(.caption)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: 300)
                .background(.ultraThinMaterial)
                .cornerRadius(12)
                .shadow(radius: 5)
                .padding(.top, 20)
            }
        }
    }

    // MARK: - Extracted Layers

    private var mainContent: some View {
        VStack(spacing: 0) {
            List {
                Section {
                    if let recoveryState {
                        StatusHeaderView(invoice: invoice, state: recoveryState)
                    }
                }
                bannersSection
                if showEscalationSuccessToast { EmailSuccessBanner() }
                if draftExists {
                    EmailSavedBanner(onSendNow: {
                        guard let recoveryState = viewModel?.recoveryState
                        else {
                            return
                        }

                        guard
                            let generatedDraft =
                            EmailComposerService.createDraft(
                                invoice: invoice,
                                recoveryState: recoveryState
                            )
                        else {
                            return
                        }

                        draft = generatedDraft
                    })
                }
                recoveryHistorySection
                escalationActionsSection
                if isActiveInvoice
                    && !(recoveryState?.externalActionAvailable ?? false)
                    && !isInFormalDemandCooldown
                {
                    pauseResumeSection
                }
                standardActionsSection
            }
            .listStyle(.insetGrouped)
            .blur(radius: (showPauseConfirm || showCustomerReplyModal) ? 3 : 0)
        }
    }

    private var overlayIsVisible: Bool {
        showPauseConfirm || showCustomerReplyModal || showDeleteConfirm
    }

    private var dimmedOverlay: some View {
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

    private var modalsLayer: some View {
        Group {
            if showCustomerReplyModal {
                customerReplyDialog
                    .zIndex(20)
            } else if showPauseConfirm {
                VStack(spacing: 0) {
                    PauseEscalationView(
                        isPresented: $showPauseConfirm,
                        path: $path,
                        canEscalate: recoveryState?.canEscalate ?? false,
                        invoice: invoice
                    )
                }
                .padding(25)
                .zIndex(20)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            } else if showDeleteConfirm {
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

    // MARK: - Sections

    private var bannersSection: some View {
        Group {
            if showPausedBanner {
                Section {
                    InvoiceInfoBanner(
                        title: StaticContent.InvoiceDetail.pausedBannerTitle,
                        subtitle: StaticContent.InvoiceDetail
                            .pausedBannerSubTitle
                    )
                }
            } else if showEscalationDelayBanner {
                Section {
                    InvoiceInfoBanner(
                        title: escalationDelayBannerTitle,
                        subtitle: "",
                        tooltipText: isInFormalDemandCooldown
                            ? StaticContent.InvoiceDetail
                            .externalRecoveryTooltip(appName: displayAppName)
                            : nil
                    )
                }
            } else if showExternalActionBanner {
                Section {
                    InvoiceInfoBanner(
                        title: StaticContent.InvoiceDetail
                            .formalDeadlinePassedBannerTitle,
                        subtitle: StaticContent.InvoiceDetail
                            .formalDeadlinePassedBannerSubTitle
                    )
                }
            }
        }
    }

    private var showRecoveryHistory: Bool {
        invoice.disputeCount > 0 || invoice.brokenPromiseCount > 0
    }

    @ViewBuilder
    private var recoveryHistorySection: some View {
        if showRecoveryHistory {
            Section {
                RecoveryHistoryCard(
                    disputeCount: invoice.disputeCount,
                    brokenPromiseCount: invoice.brokenPromiseCount
                )
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
        }
    }

    private var escalationActionsSection: some View {
        Section {
            if isActiveInvoice {
                if canShowEscalateButton, let state = recoveryState {
                    escalateButton(for: state)
                }
                if let state = recoveryState, state.externalActionAvailable {
                    Button {
                        handleExternalAction()
                    } label: {
                        Label(
                            StaticContent.InvoiceDetail.externalActionTitle,
                            systemImage: StaticContent.InvoiceDetail
                                .externalActionImage
                        )
                        .foregroundColor(.orange)
                    }
                }
            }
            NavigationLink {
                EscalationHistoryView(invoice: invoice)
            } label: {
                Label(
                    StaticContent.InvoiceDetail.escalationHistoryTitle,
                    systemImage: StaticContent.InvoiceDetail
                        .escalationHistoryImage
                )
            }
        }
    }

    private func onModalComplete(_ resolver: DisputeResolver) {
        // Optionally act on resolver if needed (e.g., resume escalation)
        // If the dispute was resolved and invoice requires manual resume, resume now
        showResolveModal = false
        switch resolver {
        case let .promised(date):
            invoice.resolveDisputeWithPromise(date: date)
        case .declined:
            invoice.resolveDisputeAndResumeEscalation()
            deleteInvoice(
                reason: .wontPay,
                note: StaticContent.InvoiceDetail.clientDeclined
            )
        case .paid:
            invoice.resolveDisputeAndResumeEscalation()
            invoice.markAsPaid()
        }
        viewModel?.refreshState()
        try? context.save()
        dismiss()
    }

    private func escalateButton(for state: RecoveryState) -> some View {
        Button {
            if state.currentStage != .awaitingPayment {
                withAnimation(.spring()) { showCustomerReplyModal = true }
            } else {
                // path.append(AppRoute.escalationLadder(invoice))
                // uncomment and remove post testing
                if invoice.escalationUnlocked {
                    path.append(AppRoute.escalationLadder(invoice))
                } else if subscriptionManager.hasActiveSubscription {
                    invoice.escalationUnlocked = true
                    try? context.save()
                    path.append(AppRoute.escalationLadder(invoice))
                } else {
                    showPaywall = true
                }
            }
        } label: {
            HStack {
                Label(
                    escalationButtonTitle,
                    systemImage: StaticContent.InvoiceDetail
                        .esclateButtonPaperFillImage
                )
                Spacer()
                if !state.canEscalate && state.currentStage != .awaitingPayment {
                    Image(
                        systemName: StaticContent.InvoiceDetail
                            .invoiceNotYetDueImage
                    )
                    .foregroundColor(.secondary)
                    .font(.caption)
                }
            }
            .foregroundColor(
                (state.canEscalate || state.currentStage == .awaitingPayment)
                    ? .accentColor : .secondary
            )
        }
        .disabled(!state.canEscalate && state.currentStage != .awaitingPayment)
    }

    private var pauseResumeSection: some View {
        Section {
            HStack {
                Button {
                    withAnimation(.spring()) { showPauseConfirm = true }
                } label: {
                    Label(
                        StaticContent.InvoiceDetail.pauseEscalationButtonTitle,
                        systemImage: StaticContent.InvoiceDetail
                            .pauseEscalationButtonImage
                    )
                    .foregroundColor(
                        invoice.isPaused
                            || viewModel?.recoveryState?.currentStage
                            == .awaitingPayment
                            ? .gray : .blue
                    )
                }
                .disabled(
                    invoice.isPaused
                        || viewModel?.recoveryState?.currentStage
                        == .awaitingPayment
                )

                if let state = recoveryState,
                   state.currentStage != .awaitingPayment
                {
                    Spacer()
                    if invoice.requiresManualResume {
                        Button {
                            showResolveModal = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(
                                    systemName: StaticContent.InvoiceDetail
                                        .manualResumeImage
                                )
                                Text(
                                    StaticContent.InvoiceDetail
                                        .manualResumeTitle
                                )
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

    private var standardActionsSection: some View {
        Section {
            if isActiveInvoice && invoice.pauseReason != .dispute {
                Button(StaticContent.InvoiceList.markAsPaidButton) { /* markAsPaid() */
                    showMarkAsPaidConfirmation = true
                }
                Button(
                    StaticContent.InvoiceList.archiveInvoiceButton,
                    role: .destructive
                ) {
                    withAnimation(.spring()) { showDeleteConfirm = true }
                }
            }
        }
    }

    // MARK: - Custom Dialog Components

    private var customerReplyDialog: some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                Image(
                    systemName: StaticContent.InvoiceDetail
                        .customerReplyDialogImage
                )
                .font(.system(size: 40))
                .foregroundColor(.blue)
                .padding(.top, 10)

                Text(StaticContent.InvoiceDetail.checkClientResponseTitle)
                    .font(.system(size: 20, weight: .bold, design: .rounded))

                Text(
                    StaticContent.InvoiceDetail.clientResponseQuestion
                )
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
                    Text(StaticContent.InvoiceDetail.clientResponseNotReceived)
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
                    Text(StaticContent.InvoiceDetail.clientResponseReceived)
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
                    Text(StaticContent.InvoiceDetail.notNow)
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

    private func refreshStateAndReconcilePromise() {
        if invoice.resumeExpiredPromiseIfNeeded() {
            try? context.save()
        }

        viewModel?.refreshState()
    }

    private func onAppearLogic() {
        AnalyticsManager.shared.capture(
            .invoiceDetailsLoaded,
            screen: .invoiceDetail,
            properties: [
                StaticContent.InvoiceList.emailLabel: UserDefaults.standard.string(forKey: "userEmail") ?? "",
                StaticContent.InvoiceList.screenLabel: StaticContent.InvoiceDetail.screenLabelValue,
                StaticContent.postHogScreenLabel: StaticContent.InvoiceDetail.postHogLabelValue,
            ]
        )

        if invoice.lastEmailActionResult == .sent {
            draftExists = false
            invoice.lastEmailActionResult = .idle
            showSuccessBanner()
        }
        if invoice.lastEmailActionResult == .saved {
            draftExists = true
        }
        if invoice.lastEmailActionResult != .saved {
            invoice.lastEmailActionResult = .idle
        }
        refreshStateAndReconcilePromise()
        if let state = viewModel?.recoveryState,
           state.canEscalate,
           invoice.lastAcknowledgedStage != state.nextRecommendedStage
        {
            invoice.lastAcknowledgedStage = state.nextRecommendedStage
            try? context.save()
        }
    }

    private func showSuccessBanner() {
        showEscalationSuccessToast = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            withAnimation {
                showEscalationSuccessToast = false
            }
        }
    }

    ///
    func handleExternalAction() {
        path.append(AppRoute.externalHelp(invoice))
    }

    func markAsPaid() {
        invoice.lastEmailActionResult = .idle
        draftExists = false
        invoice.markAsPaid()
        AnalyticsManager.shared.capture(.invoiceMarkedPaid, screen: .invoiceDetail, properties: [
            StaticContent.InvoiceList.emailLabel: userViewModel.email,
            StaticContent.InvoiceList.screenLabel: StaticContent.InvoiceDetail.screenLabelValue,
            StaticContent.postHogScreenLabel: StaticContent.InvoiceDetail.postHogLabelValue,
        ])

        do {
            try context.save()
            viewModel?.refreshState()
            let reviewEligible = AppReviewManager.shared.shouldRequestReview(for: invoice)
            dismiss()
            if reviewEligible {
                // Delay so the system review sheet isn't swallowed by the dismissal transition.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                    requestReview()
                    AppReviewManager.shared.recordAttempt()
                }
            }
        } catch {
            AnalyticsManager.shared.logError(
                error.localizedDescription,
                screen: .invoiceList,
                attributes: [
                    StaticContent.InvoiceList.emailLabel: userViewModel.email,
                ]
            )
        }
    }

    func deleteInvoice(reason: ArchiveCategory, note: String?) {
        invoice.lastEmailActionResult = .idle
        draftExists = false
        invoice.softDelete(reason: reason, note: note)
        AnalyticsManager.shared.capture(
            .invoiceArchived,
            screen: .invoiceDetail,
            properties: [
                StaticContent.InvoiceList.emailLabel: userViewModel.email,
                StaticContent.InvoiceList.screenLabel: StaticContent.InvoiceDetail.screenLabelValue,
                StaticContent.postHogScreenLabel: StaticContent.InvoiceDetail.postHogLabelValue,
            ]
        )
        do {
            try context.save()
            viewModel?.refreshState()
            dismiss()
        } catch {
            AnalyticsManager.shared.logError(
                StaticContent.InvoiceList.errorDeletingMessage,
                screen: .invoiceDetail,
                attributes: [
                    StaticContent.InvoiceList.emailLabel: userViewModel.email,
                    StaticContent.InvoiceList.screenLabel: StaticContent.InvoiceDetail.screenLabelValue,
                    StaticContent.postHogScreenLabel: StaticContent.InvoiceDetail.postHogLabelValue,
                ]
            )
        }
    }
}
