import Foundation
import SwiftData

enum EmailActionResult: String, Codable {
    case idle
    case sent
    case cancelled
    case saved
    case failed
}
enum ArchiveCategory: String, CaseIterable, Codable {
    case wontPay
    case paidOutside
    case notWorthIt
    case manual

    var displayName: String {
        switch self {
        case .wontPay: return "Client won’t pay"
        case .paidOutside: return "Paid outside app"
        case .notWorthIt: return "Not worth pursuing"
        case .manual: return "Closed manually"
        }
    }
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
    var archiveCategoryRaw: String = ArchiveCategory.manual.rawValue
    var archiveCategory: ArchiveCategory {
        get { ArchiveCategory(rawValue: archiveCategoryRaw) ?? .manual }
        set { archiveCategoryRaw = newValue.rawValue }
    }
    var archiveNote: String?
    var isPaused: Bool = false
    var formalDemandSentAt: Date?
    var pauseReasonRaw: String?
    var pauseUntil: Date?
    var pausedAt: Date?
    var clientTypeRaw: String = ClientType.newClient.rawValue
    var lastAcknowledgedStageRaw: Int?
    var disputeJustResolved: Bool = false
    var wasPaused:Bool = false
    var pauseLiftedAt: Date?
   

   
    
    var lastAcknowledgedStage: EscalationStage? {
        get {
            guard let raw = lastAcknowledgedStageRaw else { return nil }
            return EscalationStage(rawValue: raw)
        }
        set {
            lastAcknowledgedStageRaw = newValue?.rawValue
        }
    }
    var archiveDisplayText: String {
        return "Archived • \(archiveCategory.displayName)"
    }

    // Add CaseIterable to the definition
    enum PauseReason: String, CaseIterable {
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

        var id: String { rawValue }

        var escalationInterval: Int {
            switch self {
            case .newClient:   // Normal (N) Table
                return 3
            case .paysOnTime:  // Patient (P) Table
                return 5
            case .paysLate:    // Decisive (D) Table
                return 2
            case .hardToReach: // High Priority (H) Table
                return 1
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
        let event = EscalationEvent(
            type: .paused,
            sentAt: Date(),
            messagePreview: "Invoice paused until \(date)"
        )
        escalationEvents.append(event)
    }

    // Call this for Option 2 in your Pause View
    func pauseForDispute() {
        self.isPaused = true
        self.pauseReason = .dispute
        self.pauseUntil = nil // No auto-resume date
        self.pausedAt = Date()
        let event = EscalationEvent(
            type: .paused,
            stage: EscalationStage.paused,
            sentAt: Date(),
            messagePreview: "Invoice paused due to dispute"
        )
        escalationEvents.append(event)
        
    }

    func resumeEscalation() {
        self.isPaused = false
        self.pauseReason = nil
        self.pauseUntil = nil
        self.pausedAt = nil
        let event = EscalationEvent(
            type: .resumed,
            stage: self.escalationStage,
            sentAt: Date(),
            messagePreview: "Invoice resumed",
            
        )
        escalationEvents.append(event)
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
    var paidAtDisplay: String {
        guard let paidAt = paidAt else { return "" }
        return "Paid on \(paidAt.formatted(date: .long, time: .omitted))"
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
        self.archiveNote = nil
        self.archiveCategoryRaw = ArchiveCategory.manual.rawValue
        self.gracePeriod = gracePeriod

        // Defaults
        self.paidAt = nil
        self.escalationStageRaw = EscalationStage.awaitingPayment.rawValue
        self.lastEscalationSentAt = nil
        self.formalDemandDeadline = nil
        self.deletedAt = nil
        self.isPaused = false
        self.formalDemandSentAt = nil
        self.pauseReasonRaw = nil
        self.pauseUntil = nil
        self.pausedAt = nil
        self.clientTypeRaw = clientType.rawValue
        self.lastAcknowledgedStageRaw = nil
        self.lastEmailActionResultRaw = EmailActionResult.idle.rawValue
        self.escalationEvents = []
    }

    func advanceEscalation(
        to next: EscalationStage,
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
// need to add delete reason.
    func softDelete(reason:ArchiveCategory, note: String?) {
        guard deletedAt == nil else { return }
        deletedAt = Date()
        self.archiveCategory = reason;
        self.archiveNote = note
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

