//
//  EscalationHistoryView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 15/02/26.
//

import SwiftUI

struct EscalationHistoryView: View {
    
    let invoice: Invoice
    
    // MARK: - Derived Data
    
    private var sortedEvents: [EscalationEvent] {
        invoice.escalationEvents.sorted { $0.sentAt > $1.sentAt } // latest first
    }
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    headerView
                    
                    // MARK: - Timeline (All Events)
                    VStack(spacing: 16) {
                        ForEach(Array(sortedEvents.enumerated()), id: \.element.id) { index, event in
                            TimelineItemView(event: event, isLatest: index == 0)
                        }
                    }
                    
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .frame(maxWidth: 600, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            // MARK: - Sticky Export Button
            .safeAreaInset(edge: .bottom) {
                Button(action: exportPDF) {
                    Text("Export Escalation Report")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.black)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding()
                .background(.ultraThinMaterial)
            }
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            Text("Invoice \(invoice.invoiceNumber)")
                .font(.headline)
            
            Text("Client \(invoice.clientName)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Text("Escalation History")
                .font(.title2)
                .bold()
                .padding(.top, 8)
            
            if let last = invoice.lastEscalationSentAt {
                Text("Last activity: \(last.formatted(date: .abbreviated, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            // 🔥 NEW: Status / Next Step (placeholder logic)
            if let latest = sortedEvents.first {
                if latest.type == .paid {
                    Text("Status: Paid")
                } else {
                    Text("Current Stage: \(latest.stage?.displayName ?? "N/A")")
                }
            }
        }
    }
    
    // MARK: - Actions
    private func exportPDF() {
        // TODO: Implement PDF export for escalation report
        print("Export Escalation Report tapped for invoice: \(invoice.invoiceNumber)")
    }
}
