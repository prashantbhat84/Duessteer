//
//  InvoiceListView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 10/02/26.
//

import SwiftUI
import SwiftData

enum InvoiceFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case overdue = "Overdue"
    case paid = "Paid"

    var id: String { rawValue }
}

struct InvoiceListView: View {

    @State private var showingAddInvoice = false
    @State private var selectedFilter: InvoiceFilter = .all

    @Environment(\.modelContext) var context

    @Query(sort: \Invoice.createdAt, order: .reverse)
    private var invoices: [Invoice]

    @Query
    private var settings: [UserSettings]

    private var filteredInvoices: [Invoice] {
        switch selectedFilter {
        case .all:
            return invoices
        case .overdue:
            return invoices.filter { $0.isOverDue }
        case .paid:
            return invoices.filter { $0.isPaid }
        }
    }

    var body: some View {
        VStack {

            // CASE 1 — No invoices at all
            if invoices.isEmpty {
                InvoiceEmptyStateView()

            } else {

                Picker("Filter", selection: $selectedFilter) {
                    ForEach(InvoiceFilter.allCases) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // CASE 2 — Filter removed all results
                if filteredInvoices.isEmpty {
                    FilterEmptyStateView(filter: selectedFilter)

                } else {

                    // CASE 3 — Show list
                    List {
                        ForEach(filteredInvoices) { invoice in
                            NavigationLink {
                                InvoiceDetailView(invoice: invoice)
                            } label: {
                                InvoiceRowView(invoice: invoice)
                            }
                            .swipeActions(edge: .trailing) {

                                Button(role: .destructive) {
                                    delete(invoice)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }

                                if !invoice.isPaid {
                                    Button {
                                        markAsPaid(invoice)
                                    } label: {
                                        Label("Mark Paid", systemImage: "checkmark.circle")
                                    }
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
        }
        .navigationTitle("Invoices")
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    // Settings later
                } label: {
                    Image(systemName: "gearshape")
                }
            }

            ToolbarItem(placement: .navigationBarTrailing) {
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
        .onAppear {
            if settings.isEmpty {
                context.insert(UserSettings())
            }
        }
    }

    // MARK: - Actions

    private func delete(_ invoice: Invoice) {
        context.delete(invoice)
    }

    private func markAsPaid(_ invoice: Invoice) {
        invoice.isPaid = true
    }
}

#Preview {
    InvoiceListView()
        .modelContainer(for: Invoice.self)
}
