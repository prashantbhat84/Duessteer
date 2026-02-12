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
            Picker("Filter", selection: $selectedFilter) {
                ForEach(InvoiceFilter.allCases) { filter in
                    Text(filter.rawValue).tag(filter)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            if invoices.isEmpty {
                InvoiceEmptyStateView()
            } else {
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
                                    Label("Paid", systemImage: "checkmark")
                                }
                                .tint(.green)
                            }
                        }
                    }
                }

                .listStyle(.insetGrouped)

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

        }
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

