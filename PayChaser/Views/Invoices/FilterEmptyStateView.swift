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
            return StaticContent.FilterEmptyState.all
        case .overdue:
            return StaticContent.FilterEmptyState.overdue
        case .paid:
            return StaticContent.FilterEmptyState.paid
        }
    }
    
    private var message: String {
        switch filter {
        case .all:
            return StaticContent.FilterEmptyState.createInvoice
        case .overdue:
            return StaticContent.FilterEmptyState.allInvoices
        case .paid:
            return StaticContent.FilterEmptyState.paidInvoices
        }
    }
    
    private var iconName: String {
        switch filter {
        case .all:
            return StaticContent.FilterEmptyState.docText
        case .overdue:
            return StaticContent.FilterEmptyState.checkmarkShield
        case .paid:
            return StaticContent.checkmarkCircleIcon
        }
    }
}
