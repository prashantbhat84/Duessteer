#if DEBUG
import Foundation

extension Invoice {
    static func makeTestInvoice(
        stage: EscalationStage,
        clientType: ClientType, // Added
        daysFromDueDate: Int,
        gracePeriodDays: Int,
        paid: Bool,
        lastEscalationDaysAgo: Int?,
        formalDeadlineDaysFromNow: Int?,
        isPaused: Bool,        // Added
        pauseReason: PauseReason? // Added
    ) -> Invoice {
        
        let invoice = Invoice(
            clientName: "Test Client",
            invoiceNumber: "INV-001",
            amount: 100.0,
            clientEmail: "test@example.com",
            currency: "USD",
            dueDate: Calendar.current.date(byAdding: .day, value: -daysFromDueDate, to: Date()) ?? Date(),
            gracePeriod: gracePeriodDays,
            clientType: clientType // Pass this to the constructor
        )
        
        invoice.escalationStage = stage
        invoice.paidAt = paid ? Date() : nil
        invoice.isPaused = isPaused
        invoice.pauseReason = pauseReason
        
        if let lastDays = lastEscalationDaysAgo {
            invoice.lastEscalationSentAt = Calendar.current.date(byAdding: .day, value: -lastDays, to: Date())
        }
        
        if let deadlineOffset = formalDeadlineDaysFromNow {
            invoice.formalDemandDeadline = Calendar.current.date(byAdding: .day, value: deadlineOffset, to: Date())
        }
        
        return invoice
    }
}
#endif
