import StoreKit
import SwiftData
import SwiftUI

struct InvoiceListView: View {
    @State private var showingAddInvoice = false
    @State private var selectedFilter: InvoiceFilter = .all
    @State private var showSettings = false
    @State private var navigationPath = NavigationPath()
    @State private var userViewModel = UserViewModel()
    @State private var showPayWall = false

    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.requestReview) private var requestReview
    @Environment(AppConfigViewModel.self)
    private var appConfigViewModel

    @State private var notificationRouter =
        NotificationNavigationRouter.shared
    @Query(
        sort: [
            SortDescriptor(\Invoice.createdAt, order: .reverse),
        ]
    )
    private var invoices: [Invoice]

    private let engine = RecoveryEngine()

    // MARK: - Filter Logic

    private var filteredInvoices: [Invoice] {
        switch selectedFilter {
        case .all:
            return invoices.filter {
                $0.deletedAt == nil && $0.paidAt == nil && $0.isPaused == false
            }

        case .overdue:
            // Ensure paused items don't show up here if they are deleted or paid
            return invoices.filter {
                $0.isPaused == true && $0.deletedAt == nil && $0.paidAt == nil
            }

        case .paid:
            // This acts as your "Archive".
            // If it's paid OR deleted, it comes here.
            return invoices.filter {
                $0.paidAt != nil || $0.deletedAt != nil
            }
        }
    }

    // MARK: - Body

    var body: some View {
        NavigationStack(path: $navigationPath) { // Bind the path here
            Group {
                if invoices.isEmpty {
                    InvoiceEmptyStateView()
                } else {
                    invoiceListContent
                }
            }
            .navigationTitle(StaticContent.Navigation.InvoiceTitle)
            // FIX: This tells the stack how to navigate when an Invoice is selected
            .navigationDestination(for: Invoice.self) { invoice in
                InvoiceDetailView(invoice: invoice, path: $navigationPath)
            }
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case let .escalationLadder(invoice):
                    EscalationLadderView(
                        invoice: invoice,
                        path: $navigationPath,
                        context: context
                    )
                case let .externalHelp(invoice):
                    ExternalHelpView(invoice: invoice)
                default:
                    EmptyView()
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: StaticContent.InvoiceList.settingsImage)
                    }

                    Button {
                        showingAddInvoice = true
                    } label: {
                        Image(systemName: StaticContent.InvoiceList.addInvoiceImage)
                    }
                }
            }
            .sheet(isPresented: $showingAddInvoice) {
                AddInvoiceView()
            }
            .sheet(isPresented: $showSettings) {
                SettingsSheetView(onUpgradeTapped: {
                    showSettings = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        showPayWall = true
                    }
                })
                .presentationDragIndicator(.visible)
                .task {
                    do {
                        try await Task { @MainActor in
                            try await userViewModel.refreshSubscriptionStatus()
                        }.value
                    } catch {
                        // Optionally log the error
                        AnalyticsManager.shared.logError("\(StaticContent.InvoiceList.subscriptionStatusErrorMessage) \(error.localizedDescription)")
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $showPayWall) {
            PaywallView()
        }
        .onAppear {
            reconcileExpiredPromisePauses()
            openPendingNotificationInvoice()

            AnalyticsManager.shared.capture(
                .invoiceListLoaded,
                screen: .invoiceList,
                properties: [
                    StaticContent.InvoiceList.emailLabel:
                        userViewModel.email,
                    StaticContent.InvoiceList.screenLabel:
                        StaticContent.InvoiceList.screenLabelValue,
                    StaticContent.postHogScreenLabel:
                        StaticContent.InvoiceList.postHogLabelValue,
                ]
            )
        }
        .onChange(
            of: notificationRouter.pendingInvoiceId
        ) { _, _ in
            openPendingNotificationInvoice()
        }
        .onChange(of: invoices.map(\.id)) { _, _ in
            openPendingNotificationInvoice()
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }

            reconcileExpiredPromisePauses()
            openPendingNotificationInvoice()
        }
    }

    // MARK: - List

    private var invoiceListContent: some View {
        List {
            Section {
                if !invoices.isEmpty {
                    InvoiceMetricsView(invoices: invoices)
                        .listRowInsets(
                            EdgeInsets(
                                top: 0,
                                leading: 0,
                                bottom: 0,
                                trailing: 0
                            )
                        ).listRowBackground(Color.clear)
                }

                Picker(
                    StaticContent.filter,
                    selection: $selectedFilter.animation(.spring())
                ) {
                    ForEach(InvoiceFilter.allCases) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
            }
            .listRowBackground(Color.clear) // Optional: makes picker look cleaner
            .listRowInsets(EdgeInsets())

            if filteredInvoices.isEmpty {
                FilterEmptyStateView(filter: selectedFilter)
                    .listRowSeparator(.hidden)
            } else {
                // Using the computed property directly here ensures
                // the tab change reflects the data immediately.

                ForEach(filteredInvoices) { invoice in
                    row(invoice)
                }
            }
        }
        .listStyle(.insetGrouped)
        // CRITICAL: This forces the list to identity-swap when the tab changes,
        // solving the "not refreshing on tab change" bug.
        .id(selectedFilter)
    }

    // MARK: - Row Builder

    private func row(_ invoice: Invoice) -> some View {
        // FIX: Using NavigationLink(value:) triggers the .navigationDestination
        NavigationLink(value: invoice) {
            InvoiceRowView(
                invoice: invoice,
                state: engine.evaluate(invoice: invoice)
            )
        }
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                delete(invoice)
            } label: {
                Label(
                    StaticContent.InvoiceList.archiveInvoiceButton,
                    systemImage: StaticContent.InvoiceList.archiveInvoiceIcon
                )
            }

            if invoice.paidAt == nil {
                Button {
                    markAsPaid(invoice)
                } label: {
                    Label(
                        StaticContent.InvoiceList.markAsPaidButton,
                        systemImage: StaticContent.checkmarkCircleIcon
                    )
                }
                .tint(.green)
            }
        }
    }

    private func openPendingNotificationInvoice() {
        guard let invoiceId =
            notificationRouter.pendingInvoiceId
        else {
            return
        }

        NotificationFlowLog.log(
            "openPending: entry pendingInvoiceId=\(invoiceId), "
                + "loadedInvoices=\(invoices.count)"
        )

        guard let invoice = invoices.first(
            where: { $0.id == invoiceId }
        ) else {
            // The @Query has not loaded this invoice yet (cold launch).
            // A later re-invocation once it is available will retry.
            NotificationFlowLog.log(
                "openPending: invoice not yet in @Query — awaiting load"
            )
            return
        }

        // Do not open invoices that have already been archived/deleted.
        guard invoice.deletedAt == nil else {
            NotificationFlowLog.log(
                "openPending: invoice \(invoiceId) is archived/deleted — skip"
            )
            return
        }

        // Reconcile against the current clock BEFORE pushing the detail
        // view, so an expired promise pause is resumed and the correct
        // CTA is available the moment the destination appears — never
        // dependent on notification timing or a later refresh tick.
        NotificationFlowLog.log(
            "openPending: pre-reconcile isPaused=\(invoice.isPaused), "
                + "pauseReason=\(invoice.pauseReason.map(\.rawValue) ?? "nil"), "
                + "promiseBroken=\(invoice.isPromiseBroken())"
        )
        reconcileExpiredPromisePauses()
        NotificationFlowLog.log(
            "openPending: post-reconcile isPaused=\(invoice.isPaused) "
                + "(target reconciled & saved before navigation)"
        )

        // Close anything that could cover the destination.
        showingAddInvoice = false
        showSettings = false
        showPayWall = false

        // Ensure the notification always lands directly on
        // the requested invoice rather than stacking onto
        // some previous navigation state.
        navigationPath = NavigationPath()
        navigationPath.append(invoice)
        NotificationFlowLog.log(
            "openPending: navigated to invoice \(invoiceId)"
        )
        notificationRouter.clearPendingInvoice()
    }

    private func reconcileExpiredPromisePauses() {
        var didChange = false

        for invoice in invoices {
            if invoice.resumeExpiredPromiseIfNeeded() {
                didChange = true
            }
        }

        guard didChange else {
            NotificationFlowLog.log(
                "reconcile: no expired promise pauses to resume"
            )
            return
        }

        do {
            try context.save()
            NotificationFlowLog.log(
                "reconcile: resumed expired promise pause(s) and saved context"
            )
        } catch {
            AnalyticsManager.shared.logError(
                error.localizedDescription,
                screen: .invoiceList,
                attributes: [
                    StaticContent.InvoiceList.emailLabel:
                        userViewModel.email,
                ]
            )
        }
    }

    // MARK: - Actions

    private func delete(_ invoice: Invoice) {
        do {
            invoice.softDelete(reason: .manual, note: StaticContent.InvoiceList.deletedMessage)
            try context.save()
            AnalyticsManager.shared.capture(
                .invoiceArchived,
                screen: .invoiceList,
                properties: [
                    StaticContent.InvoiceList.emailLabel: userViewModel.email,
                    StaticContent.InvoiceList.screenLabel: StaticContent.InvoiceList.screenLabelValue,
                ]
            )
        } catch {
            AnalyticsManager.shared.logError(
                StaticContent.InvoiceList.errorDeletingMessage,
                screen: .invoiceList,
                attributes: [
                    StaticContent.InvoiceList.emailLabel: userViewModel.email,
                    StaticContent.InvoiceList.screenLabel: StaticContent.InvoiceList.screenLabelValue,
                ]
            )
        }
    }

    private func markAsPaid(_ invoice: Invoice) {
        do {
            try context.save()
            invoice.markAsPaid()
            AnalyticsManager.shared.capture(.invoiceMarkedPaid, screen: .invoiceList, properties: [
                StaticContent.InvoiceList.emailLabel: userViewModel.email,
            ])

            if AppReviewManager.shared.shouldRequestReview(for: invoice) {
                requestReview()
                AppReviewManager.shared.recordAttempt()
            }
        } catch {
            AnalyticsManager.shared.logError(StaticContent.InvoiceList.errorMarkingAsPaidMessage, screen: .invoiceList, attributes: [
                StaticContent.InvoiceList.emailLabel: userViewModel.email,
            ])
        }
    }
}
