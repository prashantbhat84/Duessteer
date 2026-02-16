//
//  FilterEmptyStateView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 15/02/26.
//

import SwiftUI

struct FilterEmptyStateView: View {
    
    let filter: InvoiceFilter
    
    var body: some View {
        VStack(spacing: 16) {
            
            Image(systemName: iconName)
                .font(.system(size: 40))
                .foregroundColor(.secondary)
            
            Text(title)
                .font(.headline)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
    
    private var title: String {
        switch filter {
        case .all:
            return "No invoices found."
        case .overdue:
            return "No overdue invoices."
        case .paid:
            return "No paid invoices."
        }
    }
    
    private var message: String {
        switch filter {
        case .all:
            return "Create an invoice to start tracking payments."
        case .overdue:
            return "All invoices are currently on track."
        case .paid:
            return "Paid invoices will appear here."
        }
    }
    
    private var iconName: String {
        switch filter {
        case .all:
            return "doc.text"
        case .overdue:
            return "checkmark.shield"
        case .paid:
            return "checkmark.circle"
        }
    }
}
