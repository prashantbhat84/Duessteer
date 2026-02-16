//
//  DangerZoneView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 15/02/26.
//

import SwiftUI
import SwiftData

struct DangerZoneView: View {
    
    @Bindable var invoice: Invoice
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @State private var showDeleteConfirm = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            Text("Danger Zone")
                .font(.headline)
                .foregroundStyle(.red)
            
            Button("Mark as Paid") {
                invoice.paidAt = Date()
            }
            .disabled(invoice.paidAt != nil)
            
            Button("Delete Invoice", role: .destructive) {
                showDeleteConfirm = true
            }
        }
        .confirmationDialog(
            "Delete this invoice permanently?",
            isPresented: $showDeleteConfirm
        ) {
            Button("Delete", role: .destructive) {
                context.delete(invoice)
                try? context.save()
                dismiss()
            }
            
            Button("Cancel", role: .cancel) { }
        }
    }
}
