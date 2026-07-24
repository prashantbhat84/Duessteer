//
//  EscalationReportPDFService.swift
//  Duesteer
//
//  Created by Prashant Bhat on 06/06/26.
//


import UIKit
import SwiftData

final class EscalationReportPDFService {
    
  
    
    
    enum AppInfo {
        static let appName =
        Bundle.main.object(
            forInfoDictionaryKey: "CFBundleDisplayName"
        ) as? String ?? StaticContent.AddInvoice.fallbackAppName
    }
    
    
    
    
    private func drawText(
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
    
    private func drawDivider(y: CGFloat) {
        
        let path = UIBezierPath()
        
        path.move(to: CGPoint(x: 50, y: y))
        path.addLine(to: CGPoint(x: 560, y: y))
        
        UIColor.lightGray.setStroke()
        path.lineWidth = 1
        path.stroke()
    }
    private func drawFooter(
        startY: CGFloat,
        appName: String
    ) {
        
        drawDivider(y: startY)
        
        drawText(
            StaticContent.EscalationReportPDF.generatedUsing(appName: appName),
            x: 50,
            y: startY + 20,
            font: .boldSystemFont(ofSize: 12)
        )

        drawText(
    StaticContent.EscalationReportPDF.disclaimer,
    x: 50,
    y: startY + 45,
    font: .systemFont(ofSize: 11)
        )
    }
    private func drawTimeline(
        events: ReversedCollection<[EscalationEvent]>,
        offsetY: CGFloat = 0
    ) -> CGFloat {

        let titleY: CGFloat = 360 + offsetY
        let startY: CGFloat = 430 + offsetY
        let eventSpacing: CGFloat = 70
        
        drawText(
            StaticContent.EscalationReportPDF.escalationTimelineTitle,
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
    /// Draws the invoice detail rows and returns the Y of the last row
    /// (the client row) so the caller can position the divider beneath it.
    @discardableResult
    private func drawInvoiceSection(
        report: EscalationReport,
        invoice: Invoice
    ) -> CGFloat {
        let rowSpacing: CGFloat = 40

        drawText(
            StaticContent.EscalationReportPDF.invoiceDetailsTitle,
            x: 50,
            y: 180,
            font: .systemFont(ofSize: 14)
        )

        drawText(
            StaticContent.EscalationReportPDF.invoiceNumberLabel,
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
            StaticContent.EscalationReportPDF.amountLabel,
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

        var rowY: CGFloat = 310

        let companyName = invoice.companyName?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if let companyName, !companyName.isEmpty {
            drawText(
                StaticContent.EscalationReportPDF.organizationLabel,
                x: 50,
                y: rowY,
                font: .systemFont(ofSize: 14)
            )

            drawText(
                companyName,
                x: 180,
                y: rowY,
                font: .boldSystemFont(ofSize: 14)
            )

            rowY += rowSpacing
        }

        drawText(
            StaticContent.EscalationReportPDF.clientLabel,
            x: 50,
            y: rowY,
            font: .systemFont(ofSize: 14)
        )

        drawText(
            report.clientName,
            x: 180,
            y: rowY,
            font: .boldSystemFont(ofSize: 14)
        )

        return rowY
    }
    private func drawHeader(
        report: EscalationReport,
        invoice: Invoice
    ) {
        
        drawText(
            StaticContent.EscalationReportPDF.reportTitle,
            x: 400,
            y: 50,
            font: .boldSystemFont(ofSize: 24)
        )

        drawText(
            StaticContent.EscalationReportPDF.generatedOn(
                dateText: report.generatedAt.formatted(date: .abbreviated, time: .omitted)
            ),
            x: 400,
            y: 85,
            font: .systemFont(ofSize: 12)
        )

        drawText(
            StaticContent.EscalationReportPDF.referenceNumber(invoiceNumber: report.invoiceNumber),
            x: 400,
            y: 105,
            font: .systemFont(ofSize: 12)
        )
    }
    
    
    func generatePDF(
        report: EscalationReport,
        invoice: Invoice,
        
    ) -> URL? {
        var sortedEvents: [EscalationEvent] {
            
            return invoice.escalationEvents.filter{$0.type != .created }.sorted { $0.sentAt > $1.sentAt } // latest first
        }
        let hasCompanyName = !(invoice.companyName?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? "").isEmpty
        let sectionOffset: CGFloat = hasCompanyName ? 40 : 0

        let estimatedHeight =
        600 +
        sectionOffset +
        CGFloat(sortedEvents.count * 70)

        let pageRect = CGRect(
            x: 0,
            y: 0,
            width: 612,
            height: max(792, estimatedHeight)
        )
        
        let format = UIGraphicsPDFRendererFormat()
        
        let renderer = UIGraphicsPDFRenderer(
            bounds: pageRect,
            format: format
        )
        
        
        
        let data = renderer.pdfData { context in
            
            context.beginPage()
            
            drawHeader(
                report: report,
                invoice: invoice
            )
            
            drawDivider(y: 150)
            
            let clientRowY = drawInvoiceSection(
                report: report,
                invoice: invoice
            )

            drawDivider(y: clientRowY + 20)

            let footerStartY = drawTimeline(
                events: sortedEvents.reversed(),
                offsetY: sectionOffset
            )
            
            drawFooter(
                startY: footerStartY,
                appName: AppInfo.appName
            )
        }
        
        let fileName = StaticContent.EscalationReportPDF.fileName(
            invoiceNumber: report.invoiceNumber,
            uuid: UUID().uuidString
        )
        
        let url = FileManager.default
            .temporaryDirectory
            .appendingPathComponent(fileName)
        
        do {
            try data.write(to: url)
            return url
        } catch {
            AnalyticsManager.shared.logError(error.localizedDescription)
            return nil
        }
    }
}

