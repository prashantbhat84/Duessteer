//
//  EscalationHistoryView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 15/02/26.
//
import SwiftUI

struct EscalationHistoryView: View {
    
    let invoice: Invoice
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            Text("Escalation History")
                .font(.headline)
            
            if let last = invoice.lastEscalationSentAt {
                Text("Last escalation sent on \(last.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text("No escalations sent yet.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        
        
    }
}
