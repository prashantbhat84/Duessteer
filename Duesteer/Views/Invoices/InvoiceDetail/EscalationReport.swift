//
//  EscalationReport.swift
//  Duesteer
//
//  Created by Prashant Bhat on 03/06/26.
//

import Foundation


struct EscalationReport {
    let invoiceNumber: String
    let clientName: String

    let generatedAt: Date

    let amount: Decimal
    let dueDate: Date?

    let events: [EscalationEvent]
}
extension EscalationReport {

    static func from(invoice: Invoice) -> Self {

        EscalationReport(
            invoiceNumber: invoice.invoiceNumber,
            clientName: invoice.clientName,
            generatedAt: Date(),
            amount: Decimal(invoice.amount),
            dueDate: invoice.dueDate,
            events: invoice.escalationEvents
                .sorted { $0.sentAt < $1.sentAt }
        )
    }
}
