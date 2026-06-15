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

    @Query(
        sort: [
            SortDescriptor(\Invoice.createdAt, order: .reverse)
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
        NavigationStack(path: $navigationPath) {  // Bind the path here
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
                case .escalationLadder(let invoice):
                    EscalationLadderView(
                        invoice: invoice,
                        path: $navigationPath,
                        context: context
                    )
                case .externalHelp(let invoice):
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
                        Image(systemName: "gearshape")
                    }

                    Button {
                        showingAddInvoice = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingAddInvoice) {
                AddInvoiceView()
            }
            .sheet(isPresented: $showSettings) {
                SettingsSheetView(onUpgradeTapped:{
                    print("onpgrade tapped")
                    showSettings = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                   showPayWall = true
                               }
                })
//                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
                    .task {
                        do {
                            try await Task { @MainActor in
                                try await userViewModel.refreshSubscriptionStatus()
                            }.value
                        } catch {
                            // Optionally log the error
                             print("Failed to refresh subscription status: \(error)")
                        }
                    }
            }
           
        }
        .fullScreenCover(isPresented: $showPayWall) {
            PaywallView()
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
                    "Filter",
                    selection: $selectedFilter.animation(.spring())
                ) {
                    ForEach(InvoiceFilter.allCases) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
            }
            .listRowBackground(Color.clear)  // Optional: makes picker look cleaner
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

    // MARK: - Actions

    private func delete(_ invoice: Invoice) {
        invoice.softDelete(reason: .manual, note: "Deleted from list view")
        try? context.save()
    }

    private func markAsPaid(_ invoice: Invoice) {
        invoice.markAsPaid()
        try? context.save()
    }
}

