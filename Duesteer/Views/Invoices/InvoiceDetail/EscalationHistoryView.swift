//
//  EscalationHistoryView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 15/02/26.
//

import SwiftUI
import UIKit

struct EscalationHistoryView: View {
    let invoice: Invoice
    @State private var exportURL: URL?
    @State private var showShareSheet = false
    @State private var isPreparingShare = false
    
    // MARK: - Derived Data
    
    private var sortedEvents: [EscalationEvent] {
        
        return invoice.escalationEvents.sorted {
            $0.sentAt > $1.sentAt
        }  // latest first
    }
    
    private var exportableEvents: [EscalationEvent] {
        invoice.escalationEvents.filter {
            $0.type != .created
        }
    }
    
    private var canExportReport: Bool {
        !exportableEvents.isEmpty
    }
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    headerView
                    
                    // MARK: - Timeline (All Events)
                    
                    VStack(spacing: 16) {
                        ForEach(
                            Array(sortedEvents.enumerated()),
                            id: \.element.id
                        ) { index, event in
                            TimelineItemView(event: event, isLatest: index == 0)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .frame(maxWidth: 600, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .sheet(isPresented: $showShareSheet,
                   onDismiss: {
                isPreparingShare = false
            }) {
                if let exportURL {
                    ShareSheet(items: [exportURL])
                }
            }
            .overlay {
                if isPreparingShare {
                    ZStack {
                        Color.black.opacity(0.2)
                            .ignoresSafeArea()
                        
                        VStack(spacing: 12) {
                            ProgressView()
                            
                            Text("Preparing share options...")
                                .font(.caption)
                        }
                        .padding(20)
                        .background(.ultraThinMaterial)
                        .cornerRadius(12)
                    }
                }
            }
            
            // MARK: - Sticky Export Button
            
            .safeAreaInset(edge: .bottom) {
                if canExportReport {
                    
                    Button(action: { exportPDF() }) {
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
                    .disabled(!canExportReport)
                    
                } else {
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Label(
                            "No recovery activity yet",
                            systemImage: "info.circle"
                        )
                        .font(.headline)
                        
                        Text(
                            "Reports become available after the first recovery action."
                        )
                        .font(.caption)
                    }
                    .padding()
                    .background(Color.blue.opacity(0.08))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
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
                Text(
                    "Last activity: \(last.formatted(date: .abbreviated, time: .shortened))"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            
            // 🔥 NEW: Status / Next Step (placeholder logic)
            if let latest = sortedEvents.first {
                if latest.type == .paid {
                    Text("Status: Paid")
                } else {
                    Text("Current Stage: \(latest.stage?.displayName ?? "Not yet due")")
                }
            }
        }
    }
    
    // MARK: - Actions
    private func exportPDF() {
        isPreparingShare = true
        
        let report = EscalationReport.from(invoice: invoice)
        
        let service = EscalationReportPDFService()
        
        if let url = service.generatePDF(
            report: report,
            invoice: invoice,
            
        ) {
            exportURL = url
            showShareSheet = true
        }
    }
}
