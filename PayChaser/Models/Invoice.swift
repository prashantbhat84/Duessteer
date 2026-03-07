import Foundation
import SwiftData

@Model
final class Invoice {
    @Attribute(.unique) var id: UUID
    var clientName: String
    var invoiceNumber: String
    var amount: Double
    var currency: String
    var clientEmail: String
    var createdAt: Date
    var dueDate: Date
    var gracePeriod: Int
    var paidAt: Date?
    var escalationStageRaw: Int
    var lastEscalationSentAt: Date?
    var formalDemandDeadline: Date?
    var deletedAt: Date?

    var escalationStage: EscalationStage {
        get { EscalationStage(rawValue: escalationStageRaw) ?? .awaitingPayment }
        set { escalationStageRaw = newValue.rawValue }
    }

    init(id: UUID = UUID(), clientName: String, invoiceNumber: String, amount: Double, clientEmail: String, currency: String, createdAt: Date = Date(), dueDate: Date, gracePeriod: Int = 0) {
        self.id = id
        self.clientName = clientName
        self.invoiceNumber = invoiceNumber
        self.amount = amount
        self.currency = currency
        self.clientEmail = clientEmail
        self.createdAt = createdAt
        self.dueDate = dueDate
        self.gracePeriod = gracePeriod
        self.escalationStageRaw = EscalationStage.awaitingPayment.rawValue
    }

    func advanceEscalation(to next: EscalationStage, now: Date = Date()) {
        // Ensure we are actually advancing (Rule 9 & 10)
        guard next.rawValue == self.escalationStage.rawValue + 1 else { return }
        
        self.escalationStage = next
        self.lastEscalationSentAt = now

        // If we just entered formal demand, set the legal deadline (Rule 13)
        if next == .formalDemandLetter {
            self.formalDemandDeadline = Calendar.current.date(byAdding: .day, value: 7, to: now)
        }
    }
    func softDelete() {
           guard deletedAt == nil else { return }
           deletedAt = Date()
       }
    var formattedAmount: String {
          amount.formatted(
              .currency(code: currency.uppercased())
              .locale(.current)
          )
      }
  
}
