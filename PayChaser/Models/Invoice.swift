//
//  Invoice.swift
//  PayChaser
//
//  Created by Prashant Bhat on 12/02/26.
//
import Foundation
import SwiftData

@Model
final class Invoice {
    
    @Attribute(.unique)
    var id: UUID
    
    var clientName: String
    var invoiceNumber: String
    var amount: Double
    var currency: String
    var clientEmail: String
    
    var createdAt: Date
    var dueDate: Date
    
    // NEW FIELDS
    var paidAt: Date?
    var escalationStageRaw: Int
    var lastEscalationSentAt: Date?
    
    init(
        id: UUID = UUID(),
        clientName: String,
        invoiceNumber: String,
        amount: Double,
        clientEmail: String,
        currency: String,
        createdAt: Date = Date(),
        dueDate: Date
    ) {
        self.id = id
        self.clientName = clientName
        self.invoiceNumber = invoiceNumber
        self.amount = amount
        self.currency = currency
        self.createdAt = createdAt
        self.dueDate = dueDate
        self.clientEmail = clientEmail
        
        self.paidAt = nil
        self.escalationStageRaw = EscalationStage.awaitingPayment.rawValue
        self.lastEscalationSentAt = nil
    }
    func advanceEscalation(now: Date = Date()) {
        if let next = escalationStage.next {
            escalationStage = next
            lastEscalationSentAt = now
        }
    }
    var formattedAmount: String {
        amount.formatted(
            .currency(code: currency.uppercased())
            .locale(.current)
        )
    }


}
extension Invoice {
    
    var escalationStage: EscalationStage {
        get { EscalationStage(rawValue: escalationStageRaw) ?? .awaitingPayment }
        set { escalationStageRaw = newValue.rawValue }
    }
}
extension Invoice {
    
    var displayStageText: String {
        if paidAt != nil {
            return "Completed"
        }
        return escalationStage.displayName

    }
}



