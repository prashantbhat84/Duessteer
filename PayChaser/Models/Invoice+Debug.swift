//
//  Invoice+Debug.swift
//  PayChaser
//
//  Created by Prashant Bhat on 19/02/26.
//
#if DEBUG
import Foundation

extension Invoice {
    
    static func makeTestInvoice(
        stage: EscalationStage,
        overdueDays: Int,
        paid: Bool = false,
        lastEscalationDaysAgo: Int? = nil,
        formalDeadlineDaysFromNow: Int? = nil
    ) -> Invoice {
        
        let now = Date()
        let dueDate = Calendar.current.date(byAdding: .day, value: -overdueDays, to: now)!
        
        let invoice = Invoice(
            clientName: "Debug Client",
            invoiceNumber: UUID().uuidString,
            amount: 1000,
            clientEmail: "debug@test.com",
            currency: "USD",
            dueDate: dueDate
        )
        
        invoice.escalationStage = stage
        
        if paid {
            invoice.paidAt = now
        }
        
        if let daysAgo = lastEscalationDaysAgo {
            invoice.lastEscalationSentAt =
                Calendar.current.date(byAdding: .day, value: -daysAgo, to: now)
        }
        
        if let deadline = formalDeadlineDaysFromNow {
            invoice.formalDemandDeadline =
                Calendar.current.date(byAdding: .day, value: deadline, to: now)
        }
        
        return invoice
    }
}
#endif

