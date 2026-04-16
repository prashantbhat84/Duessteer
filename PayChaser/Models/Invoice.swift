import Foundation
import SwiftData

enum EmailActionResult: String, Codable {
    case idle
    case sent
    case cancelled
    case saved
    case failed
}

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
    var isPaused: Bool = false
    var formalDemandSentAt: Date?
    var pauseReasonRaw: String?
    var pauseUntil: Date?
    var pausedAt: Date?
    var clientTypeRaw: String = ClientType.newClient.rawValue
    var lastAcknowledgedStageRaw: Int?
    
    var lastAcknowledgedStage: EscalationStage? {
        get {
            guard let raw = lastAcknowledgedStageRaw else { return nil }
            return EscalationStage(rawValue: raw)
        }
        set {
            lastAcknowledgedStageRaw = newValue?.rawValue
        }
    }

    enum PauseReason: String {
        case clientRequestedExtension
        case dispute
        case internalHold
        case manual
    }

    enum ClientType: String, CaseIterable, Identifiable {
        case newClient = "New client"
        case paysOnTime = "Usually pays on time"
        case paysLate = "Often pays late"
        case hardToReach = "Hard to get a response"

        var id: String {
            rawValue
        }

        var escalationInterval: Int {
            switch self {
            case .paysOnTime:
                return 14
            case .newClient:
                return 7
            case .paysLate:
                return 5
            case .hardToReach:
                return 3
            }
        }
    }

    var lastEmailActionResultRaw: String = EmailActionResult.idle.rawValue

    var lastEmailActionResult: EmailActionResult {
        get { EmailActionResult(rawValue: lastEmailActionResultRaw) ?? .idle }
        set { lastEmailActionResultRaw = newValue.rawValue }
    }
    var requiresManualResume: Bool {
            // It requires manual resume if it's paused and there is no "auto-resume" date
            return isPaused && (pauseReason == .dispute || pauseUntil == nil)
        }

        // Call this for Option 1 in your Pause View
        func pauseForPromisedPayment(until date: Date) {
            self.isPaused = true
            self.pauseReason = .clientRequestedExtension
            self.pauseUntil = date
            self.pausedAt = Date()
        }

        // Call this for Option 2 in your Pause View
        func pauseForDispute() {
            self.isPaused = true
            self.pauseReason = .dispute
            self.pauseUntil = nil // No auto-resume date
            self.pausedAt = Date()
        }

        func resumeEscalation() {
            self.isPaused = false
            self.pauseReason = nil
            self.pauseUntil = nil
            self.pausedAt = nil
        }
    var pauseReason: PauseReason? {
        get { pauseReasonRaw.flatMap { PauseReason(rawValue: $0) } }
        set { pauseReasonRaw = newValue?.rawValue }
    }

    var clientType: ClientType {
        get { ClientType(rawValue: clientTypeRaw) ?? .newClient }
        set { clientTypeRaw = newValue.rawValue }
    }

    @Relationship(deleteRule: .cascade)
    var escalationEvents: [EscalationEvent] = []

    var escalationStage: EscalationStage {
        get { EscalationStage(rawValue: escalationStageRaw) ?? .awaitingPayment }
        set { escalationStageRaw = newValue.rawValue }
    }

    init(id: UUID = UUID(), clientName: String, invoiceNumber: String, amount: Double, clientEmail: String, currency: String, createdAt: Date = Date(), dueDate: Date, gracePeriod: Int = 0, clientType: ClientType = .newClient) {
        self.id = id
        self.clientName = clientName
        self.invoiceNumber = invoiceNumber
        self.amount = amount
        self.currency = currency
        self.clientEmail = clientEmail
        self.createdAt = createdAt
        self.dueDate = dueDate
        self.gracePeriod = gracePeriod
        self.isPaused = false
        self.paidAt = nil
        self.deletedAt = nil
        escalationStageRaw = EscalationStage.awaitingPayment.rawValue
        clientTypeRaw = clientType.rawValue
        
    }

    func advanceEscalation(
        to next: EscalationStage,
        messagePreview: String,
        now: Date = Date()
    ) {
        guard next.rawValue == escalationStage.rawValue + 1 else { return }
        escalationStage = next
        lastEscalationSentAt = now

        // ✅ CREATE EVENT
        let event = EscalationEvent(
            type: .escalation,
            stage: next,
            sentAt: now,
            messagePreview: messagePreview,
            status: StaticContent.EscalationEvent.sent,
            invoice: self
        )

        escalationEvents.append(event)

        // Formal demand logic
        if next == .formalDemandLetter {
            formalDemandSentAt = now

            formalDemandDeadline = Calendar.current.date(
                byAdding: .day,
                value: 7,
                to: now
            )
        }
    }

    func softDelete() {
        guard deletedAt == nil else { return }
        deletedAt = Date()

        let event = EscalationEvent(
            type: .archived,
            messagePreview: StaticContent.AddInvoice.archivedInvoiceMessage
        )

        event.invoice = self
        escalationEvents.append(event)
    }

    func markAsPaid() {
        guard paidAt == nil else { return }
        paidAt = Date()
        let event = EscalationEvent(
            type: .paid,
            messagePreview: StaticContent.AddInvoice.paidInvoiceMessage
        )
        event.invoice = self
        escalationEvents.append(event)
    }

    func addCreatedEvent() {
        let event = EscalationEvent(
            type: .created,
            sentAt: createdAt,
            messagePreview: StaticContent.AddInvoice.addInvoiceCreatedEventMessage(clientName: clientName, formattedAmount: formattedAmount)
        )
        event.invoice = self
        escalationEvents.append(event)
    }

    func addEditedEvent() {
        let event = EscalationEvent(
            type: .edited,
            sentAt: Date(),
            messagePreview: StaticContent.AddInvoice.editedInvoiceMessage
        )
        event.invoice = self
        escalationEvents.append(event)
    }

    var formattedAmount: String {
        amount.formatted(
            .currency(code: currency.uppercased())
                .locale(.current)
        )
    }
}
