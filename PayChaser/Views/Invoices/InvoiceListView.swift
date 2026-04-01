////
////  InvoiceListView.swift
////  PayChaser
////
//
// import SwiftUI
// import SwiftData
//
// struct InvoiceListView: View {
//
//    @State private var showingAddInvoice = false
//    @State private var selectedFilter: InvoiceFilter = .all
//    @State private var showSettings = false
//    @State private  var navigationPath = NavigationPath()
//
//    @Environment(\.modelContext) private var context
//
//    @Query(
//        sort: [
//            SortDescriptor(\Invoice.createdAt, order: .reverse)
//        ]
//    )
//    private var invoices: [Invoice]
//
//    private let engine = RecoveryEngine()
//
//    // MARK: - Filter Logic
//
//    private var filteredInvoices: [Invoice] {
//
//        switch selectedFilter {
//
//        case .all:
//            return invoices.filter { $0.paidAt == nil }
//
//        case .overdue:
//            return invoices.filter {
//                $0.deletedAt == nil &&
//                $0.paidAt == nil &&
//                engine.evaluate(invoice: $0).daysOverdue > 0
//            }
//
//        case .paid:
//            return invoices.filter {
//                $0.deletedAt == nil &&
//                $0.paidAt != nil
//            }
//        }
//    }
//
//    // MARK: - Body
//
//    var body: some View {
//        Group {
//            NavigationStack(path: $navigationPath) {
//                if invoices.isEmpty {
//                    InvoiceEmptyStateView()
//                } else {
//                    invoiceListContent
//                }
//            }
//            .navigationTitle(StaticContent.Navigation.InvoiceTitle)
//            .navigationDestination(for: Invoice.self) { invoice in
//                InvoiceDetailView(invoice: invoice, path: $navigationPath)
//            .toolbar {
//                ToolbarItemGroup(placement: .topBarTrailing) {
//
//                    Button {
//                        showSettings = true
//                    } label: {
//                        Image(systemName: "gearshape")
//                    }
//
//                    Button {
//                        showingAddInvoice = true
//                    } label: {
//                        Image(systemName: "plus.circle.fill")
//
//                    }
//                }
//            }
//            .sheet(isPresented: $showingAddInvoice) {
//                AddInvoiceView()
//            }
//            .sheet(isPresented: $showSettings) {
//                SettingsView()
//            }
//            }
//
//
//    }
//
//    // MARK: - Actions
//
//    private func delete(_ invoice: Invoice) {
//        invoice.softDelete()
//        try? context.save()
//    }
//
//    private func markAsPaid(_ invoice: Invoice) {
//        invoice.markAsPaid()
//        try? context.save()
//    }
//
//    // MARK: - List
//
//    private var invoiceListContent: some View {
//
//        List {
//
//            Picker("Filter", selection: $selectedFilter) {
//                ForEach(InvoiceFilter.allCases) { filter in
//                    Text(filter.rawValue).tag(filter)
//                }
//            }
//            .pickerStyle(.segmented)
//
//            if filteredInvoices.isEmpty {
//
//                FilterEmptyStateView(filter: selectedFilter)
//                    .listRowSeparator(.hidden)
//
//            } else {
//
//                if selectedFilter == .all {
//
//                    let active = invoices.filter { $0.deletedAt == nil && $0.paidAt == nil }
//                    let deleted = invoices.filter { $0.deletedAt != nil }
//
//                    if !active.isEmpty {
//                        Section(StaticContent.InvoiceList.activeInvoices) {
//                            ForEach(active) { invoice in
//                                row(invoice)
//                            }
//                        }
//                    }
//
//                    if !deleted.isEmpty {
//                        Section(StaticContent.InvoiceList.archivedInvoices) {
//                            ForEach(deleted) { invoice in
//                                NavigationLink {
//                                    InvoiceDetailView(invoice: invoice, viewModel:  EscalationViewModel(invoice: invoice))
//                                } label: {
//                                    InvoiceRowView(
//                                        invoice: invoice,
//                                        state: engine.evaluate(invoice: invoice)
//                                    )
//                                    .opacity(0.8)
//                                }
//                            }
//                        }
//                    }
//
//                } else {
//
//                    ForEach(filteredInvoices) { invoice in
//                        row(invoice)
//                    }
//                }
//            }
//        }
//        .listStyle(.insetGrouped)
//    }
//
//    // MARK: - Row Builder
//
//    @ViewBuilder
//    private func row(_ invoice: Invoice) -> some View {
//
//        NavigationLink {
//            InvoiceDetailView(invoice: invoice, viewModel:  EscalationViewModel(invoice: invoice))
//        } label: {
//            InvoiceRowView(
//                invoice: invoice,
//                state: engine.evaluate(invoice: invoice)
//            )
//        }
//        .swipeActions(edge: .trailing) {
//
//            Button(role: .destructive) {
//                delete(invoice)
//            } label: {
//                Label(StaticContent.InvoiceList.archiveInvoiceButton, systemImage: StaticContent.InvoiceList.archiveInvoiceIcon)
//            }
//
//            if invoice.paidAt == nil {
//                Button {
//                    markAsPaid(invoice)
//                } label: {
//                    Label(StaticContent.InvoiceList.markAsPaidButton, systemImage: StaticContent.checkmarkCircleIcon)
//                }
//                .tint(.green)
//            }
//        }
//    }
// }

import SwiftData
import SwiftUI

struct InvoiceListView: View {
    @State private var showingAddInvoice = false
    @State private var selectedFilter: InvoiceFilter = .all
    @State private var showSettings = false
    @State private var navigationPath = NavigationPath()

    @Environment(\.modelContext) private var context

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
            return invoices.filter { $0.paidAt == nil }
        case .overdue:
            return invoices.filter {
                $0.deletedAt == nil &&
                    $0.paidAt == nil &&
                    engine.evaluate(invoice: $0).daysOverdue > 0
            }
        case .paid:
            return invoices.filter {
                $0.deletedAt == nil &&
                    $0.paidAt != nil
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
                    EscalationLadderView(invoice: invoice, path: $navigationPath)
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
                SettingsView()
            }
        }
    }

    // MARK: - List

    private var invoiceListContent: some View {
        List {
            Picker("Filter", selection: $selectedFilter) {
                ForEach(InvoiceFilter.allCases) { filter in
                    Text(filter.rawValue).tag(filter)
                }
            }
            .pickerStyle(.segmented)

            if filteredInvoices.isEmpty {
                FilterEmptyStateView(filter: selectedFilter)
                    .listRowSeparator(.hidden)
            } else {
                if selectedFilter == .all {
                    let active = invoices.filter { $0.deletedAt == nil && $0.paidAt == nil }
                    let deleted = invoices.filter { $0.deletedAt != nil }

                    if !active.isEmpty {
                        Section(StaticContent.InvoiceList.activeInvoices) {
                            ForEach(active) { invoice in
                                row(invoice)
                            }
                        }
                    }

                    if !deleted.isEmpty {
                        Section(StaticContent.InvoiceList.archivedInvoices) {
                            ForEach(deleted) { invoice in
                                // FIX: Use NavigationLink(value:) for path consistency
                                NavigationLink(value: invoice) {
                                    InvoiceRowView(
                                        invoice: invoice,
                                        state: engine.evaluate(invoice: invoice)
                                    )
                                    .opacity(0.8)
                                }
                            }
                        }
                    }
                } else {
                    ForEach(filteredInvoices) { invoice in
                        row(invoice)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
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
                Label(StaticContent.InvoiceList.archiveInvoiceButton, systemImage: StaticContent.InvoiceList.archiveInvoiceIcon)
            }

            if invoice.paidAt == nil {
                Button {
                    markAsPaid(invoice)
                } label: {
                    Label(StaticContent.InvoiceList.markAsPaidButton, systemImage: StaticContent.checkmarkCircleIcon)
                }
                .tint(.green)
            }
        }
    }

    // MARK: - Actions

    private func delete(_ invoice: Invoice) {
        invoice.softDelete()
        try? context.save()
    }

    private func markAsPaid(_ invoice: Invoice) {
        invoice.markAsPaid()
        try? context.save()
    }
}
