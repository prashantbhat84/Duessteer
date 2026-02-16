//
//  InvoiceEmptyStateView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 12/02/26.
//
import SwiftUI

struct InvoiceEmptyStateView: View {

    @State private var showingAddInvoice = false

    var body: some View {
        VStack(spacing: 22) {

            Image(systemName: "doc.text")
                .font(.system(size: 50))
                .foregroundStyle(.secondary)

            Text("No invoices yet")
                .font(.system(size: 50))
                .fontWeight(.semibold)

            Text("Add your first invoice to start tracking overdue payments.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Button("Add Invoice") {
                showingAddInvoice = true
            }
            .buttonStyle(.borderedProminent)
            .font(.headline)
            .fontWeight(.bold)
            .controlSize(.large)
            .padding(.horizontal, 40)
            .padding(.top, 8)

        }
        .padding()
        .sheet(isPresented: $showingAddInvoice) {
            AddInvoiceView()
        }
        
    }
}

