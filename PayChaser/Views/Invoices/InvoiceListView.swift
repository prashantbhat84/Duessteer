//
//  InvoiceListView.swift
//  PayChaser
//

import SwiftUI
import SwiftData

struct InvoiceListView: View {

    @State private var showingAddInvoice = false
    @State private var selectedFilter: InvoiceFilter = .all

    @Environment(\.modelContext) private var context

    @Query(sort: \Invoice.createdAt, order: .reverse)
    private var invoices: [Invoice]

    private let engine = RecoveryEngine()

    // MARK: - Filter Logic

    private var filteredInvoices: [Invoice] {
        switch selectedFilter {
        case .all:
            return invoices

        case .overdue:
            return invoices.filter {
                let state = engine.evaluate(invoice: $0)
                return state.daysOverdue > 0 && $0.paidAt == nil
            }

        case .paid:
            return invoices.filter { $0.paidAt != nil }
        }
    }

    // MARK: - Body

    var body: some View {
        Group {
            if invoices.isEmpty {
                InvoiceEmptyStateView()
            } else {
                List {

                    // Filter Segmented Control
                    Picker("Filter", selection: $selectedFilter) {
                        ForEach(InvoiceFilter.allCases) { filter in
                            Text(filter.rawValue).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)

                    // Filter Empty Case
                    if filteredInvoices.isEmpty {
                        FilterEmptyStateView(filter: selectedFilter)
                            .listRowSeparator(.hidden)
                    } else {

                        // Invoice Rows
                        ForEach(filteredInvoices) { invoice in
                            NavigationLink {
                                InvoiceDetailView(invoice: invoice)
                            } label: {
                                InvoiceRowView(
                                    invoice: invoice,
                                    state: engine.evaluate(invoice: invoice)
                                )
                            }
                            .swipeActions(edge: .trailing) {

                                Button(role: .destructive) {
                                    delete(invoice)
                                 } label: {
                                    Label("Delete", systemImage: "trash")
                                }

                                if invoice.paidAt == nil {
                                    Button {
                                        markAsPaid(invoice)
                                    } label: {
                                        Label("Mark Paid", systemImage: "checkmark.circle")
                                    }
                                    .tint(.green)
                                }
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("Invoices")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAddInvoice = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddInvoice) {
            AddInvoiceView()
        }
    }

    // MARK: - Actions

    private func delete(_ invoice: Invoice) {
        context.delete(invoice)
        try? context.save()
    }

    private func markAsPaid(_ invoice: Invoice) {
        invoice.paidAt = Date()
        try? context.save()
       
    }
}
