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
    @State private var previewURL : URL?
    @State private var showPreview = false

    // MARK: - Derived Data

    private var sortedEvents: [EscalationEvent] {
       
        return invoice.escalationEvents.filter{$0.type != .created }.sorted { $0.sentAt > $1.sentAt } // latest first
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
            .sheet(isPresented: $showPreview){
                if let previewURL {
                    PDFPreviewController(url: previewURL)
                }
            }

            // MARK: - Sticky Export Button

            .safeAreaInset(edge: .bottom) {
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
    func drawText(
        _ text: String,
        x: CGFloat,
        y: CGFloat,
        font: UIFont
    ) {
        text.draw(
            at: CGPoint(x: x, y: y),
            withAttributes: [
                .font: font
            ]
        )
    }

    func drawDivider(y: CGFloat) {

        let path = UIBezierPath()

        path.move(to: CGPoint(x: 50, y: y))
        path.addLine(to: CGPoint(x: 560, y: y))

        UIColor.lightGray.setStroke()
        path.lineWidth = 1
        path.stroke()
    }
    func drawFooter(
        startY: CGFloat,
        invoiceNumber: String,
        appName: String
    ) {

        drawDivider(y: startY)

        drawText(
            "Generated using \(appName)",
            x: 50,
            y: startY + 20,
            font: .boldSystemFont(ofSize: 12)
        )

        drawText(
    """
    This report records reminder and escalation activity
    related to this invoice and is provided for record
    keeping purposes only.

    This report does not constitute legal advice.
    """,
            x: 50,
            y: startY + 45,
            font: .systemFont(ofSize: 11)
        )
    }
    func drawTimeline(
        events: ReversedCollection<[EscalationEvent]>
    ) -> CGFloat {

        let titleY: CGFloat = 360
        let startY: CGFloat = 430
        let eventSpacing: CGFloat = 70

        drawText(
            "Escalation timeline",
            x: 50,
            y: titleY,
            font: .systemFont(ofSize: 14)
        )

        let lineEndY =
            startY +
            CGFloat(max(events.count - 1, 0)) * eventSpacing

        let timelinePath = UIBezierPath()

        timelinePath.move(
            to: CGPoint(
                x: 70,
                y: startY + 8
            )
        )

        timelinePath.addLine(
            to: CGPoint(
                x: 70,
                y: lineEndY + 8
            )
        )

        UIColor.lightGray.setStroke()
        timelinePath.lineWidth = 1
        timelinePath.stroke()

        var eventY = startY

        for event in events {

            let circle = UIBezierPath(
                ovalIn: CGRect(
                    x: 62,
                    y: eventY,
                    width: 16,
                    height: 16
                )
            )

            UIColor.darkGray.setStroke()
            circle.lineWidth = 2
            circle.stroke()

            drawText(
                event.displayTitle,
                x: 95,
                y: eventY,
                font: .systemFont(ofSize: 16)
            )

            drawText(
                event.sentAt.formatted(
                    date: .abbreviated,
                    time: .shortened
                ),
                x: 95,
                y: eventY + 25,
                font: .systemFont(ofSize: 12)
            )

            eventY += eventSpacing
        }

        return eventY
    }
    func drawInvoiceSection(
        report: EscalationReport,
        invoice: Invoice
    ) {

        drawText(
            "Invoice details",
            x: 50,
            y: 180,
            font: .systemFont(ofSize: 14)
        )

        drawText(
            "Invoice number",
            x: 50,
            y: 230,
            font: .systemFont(ofSize: 14)
        )

        drawText(
            report.invoiceNumber,
            x: 180,
            y: 230,
            font: .boldSystemFont(ofSize: 14)
        )

        drawText(
            "Amount",
            x: 50,
            y: 270,
            font: .systemFont(ofSize: 14)
        )

        drawText(
            invoice.formattedAmount,
            x: 180,
            y: 270,
            font: .boldSystemFont(ofSize: 14)
        )

        drawText(
            "Client",
            x: 50,
            y: 310,
            font: .systemFont(ofSize: 14)
        )

        drawText(
            report.clientName,
            x: 180,
            y: 310,
            font: .boldSystemFont(ofSize: 14)
        )
    }
    func drawHeader(
        report: EscalationReport,
        invoice: Invoice
    ) {

        drawText(
            invoice.clientName,
            x: 50,
            y: 50,
            font: .boldSystemFont(ofSize: 20)
        )

        drawText(
            "Escalation Report",
            x: 400,
            y: 50,
            font: .boldSystemFont(ofSize: 24)
        )

        drawText(
            "Generated \(report.generatedAt.formatted(date: .abbreviated, time: .omitted))",
            x: 420,
            y: 85,
            font: .systemFont(ofSize: 12)
        )

        drawText(
            "Ref ER-\(report.invoiceNumber)",
            x: 470,
            y: 105,
            font: .systemFont(ofSize: 12)
        )
    }

    // MARK: - Actions

    private func exportPDF() {
        let report = EscalationReport.from(invoice: invoice)
        let estimatedHeight =
            600 +
            CGFloat(sortedEvents.count * 70)

        let pageRect = CGRect(
            x: 0,
            y: 0,
            width: 612,
            height: max(792, estimatedHeight)
        )
        let format = UIGraphicsPDFRendererFormat()
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

        enum AppInfo {
            static let appName =
                Bundle.main.object(
                    forInfoDictionaryKey: "CFBundleDisplayName"
                ) as? String ?? "PayChaser2"
        }

        let data = renderer.pdfData { context in
            context.beginPage()

            // Header
            drawHeader(
                report: report,
                invoice: invoice
            )

            // Divider
            drawDivider(y: 150)

            // Invoice Details
            drawInvoiceSection(
                report: report,
                invoice: invoice
            )

            // Divider
            drawDivider(y: 330)

            // Timeline
           let footerStartY = drawTimeline(
                events: sortedEvents.reversed()
            )

            // Footer
            drawFooter(
                startY: footerStartY,
                invoiceNumber: report.invoiceNumber,
                appName: AppInfo.appName
            )
        }

        let url = FileManager.default
            .temporaryDirectory
            .appendingPathComponent("EscalationReport.pdf")

        do {
            try data.write(to: url)
            previewURL = url
            showPreview = true
            print("Export Escalation Report tapped for invoice: \(invoice.invoiceNumber)")
            print(report)
            print("Generated PDF size: \(data.count) bytes")
            print(url)
        } catch {
            // Handle write error gracefully
            print("Failed to write PDF: \(error)")
        }
    }
    func drawLine(
        _ y: inout CGFloat,
        _ text: String,
        font: UIFont,
        spacing: CGFloat = 25
    ) {
        text.draw(
            at: CGPoint(x: 50, y: y),
            withAttributes: [
                .font: font
            ]
        )

       y += spacing
    }
}

