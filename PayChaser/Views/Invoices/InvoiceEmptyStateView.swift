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

            Text(StaticContent.NoInvoices.noInvoiceTitle)
                .font(.title2)
                .fontWeight(.semibold)

            Text(StaticContent.NoInvoices.noInvoiceMessage)
                
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                

            Button(StaticContent.NoInvoices.noInvoiceActionButton) {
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

