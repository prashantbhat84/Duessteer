import Foundation
import SwiftData
import SwiftUI



enum EmailActionResult: String, Codable {
    case idle
    case sent
    case cancelled
    case saved
    case failed
}
enum ArchiveCategory: String, CaseIterable, Codable {
    case wontPay
    case notWorthIt
    case manual
    case externalHelpRequired

    var displayName: String {
        switch self {
        case .wontPay: return "Client won’t pay"
        case .notWorthIt: return "Not worth pursuing"
        case .manual: return "Closed manually"
        case .externalHelpRequired: return "Recovery Journey Completed"
        }
    }
}
extension ArchiveCategory {
    static var lossReasons: [ArchiveCategory] {
        [
            .wontPay,
            .notWorthIt,
            .manual
        ]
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
    var hasUsedDisputeFlow: Bool = false
    var disputeConsumedAtStageRaw: Int?
    var promisedPaymentDate: Date?
    
    
    var disputeConsumedAtStage: EscalationStage? {
        get {
            guard let raw = disputeConsumedAtStageRaw else { return nil }
            return EscalationStage(rawValue: raw)
        }
        set {
            disputeConsumedAtStageRaw = newValue?.rawValue
        }
    }
    var hasBrokenPromise: Bool {
        guard let promisedPaymentDate else { return false }
        AnalyticsManager.shared.capture(.promiseBroken, screen: .invoiceDetail,properties: [
            "email":UserDefaults.standard.string(forKey: "userEmail") ?? ""
        ])
        return Date() > promisedPaymentDate
            && paidAt == nil
    }
    var escalationUnlocked: Bool = false
    
    

   

   
    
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
        case paysOnTime = "Pays on time"
        case paysLate = "Pays late"
        case hardToReach = "Hard to reach"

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
            messagePreview: "Invoice paused until \(date.formatted(date: .abbreviated, time: .omitted)) due to client's promise to pay)"
        )
        escalationEvents.append(event)
        let invoiceID = self.id
        let invNumber = self.invoiceNumber
        let formattedAmount = self.formattedAmount
        let nextDateForEscalation = RecoveryEngine().evaluate(invoice: self).nextAvailableDate
        Task { @MainActor in

            NotificationManager.shared.hasPermission { [invoiceID, invNumber, formattedAmount, nextDateForEscalation] granted in
                guard granted else {
                    print("notifcation  not authorised")
                    return
                }
                NotificationManager.shared.cancel(identifier: "\(invoiceID.uuidString)_escalation")
                if let _ = nextDateForEscalation {
                    NotificationManager.shared.schedule(
                        identifier: "\(invoiceID)_promise",
                        title: "Invoice #\(invNumber) promise broken by client",
                        body: "Invoice #\(invNumber) has a broken payment promise and can be esclated further. Current amount is \(formattedAmount)",
                        fireDate: Calendar.current.date(byAdding: .day, value: 1, to: date) ?? date.addingTimeInterval(60 * 60 * 24)
                    )
                }
               
            
            }
        }
    }
    //
    func pauseWithPromise(
        until date: Date,
        source: PauseReason
    ) {
        self.isPaused = true
        self.pauseReason = source
        self.pauseUntil = date
        self.pausedAt = Date()
        self.promisedPaymentDate = date

        let event = EscalationEvent(
            type: .promiseMade,
            reason: source == .dispute ? .dispute : .clientRequestedExtension,
            stage: escalationStage,
            sentAt: Date(),
            messagePreview: "Payment promised by \(date.formatted(date: .abbreviated, time: .omitted))"
        )
        
        AnalyticsManager.shared.capture(
            .promiseCreated,
            screen: .invoiceDetail,
            properties: [
                StaticContent.InvoiceList.emailLabel : UserDefaults.standard.string(forKey: "userEmail") ?? "",
                StaticContent.InvoiceList.screenLabel: StaticContent.InvoiceDetail.screenLabelValue,
                StaticContent.postHogScreenLabel: StaticContent.InvoiceDetail.postHogLabelValue,
            ]
        )
        escalationEvents.append(event)
        let invoiceID = self.id
        let invNumber = self.invoiceNumber
        let formattedAmount = self.formattedAmount
        let nextDateForEscalation = RecoveryEngine().evaluate(invoice: self).nextAvailableDate
        Task { @MainActor in

            NotificationManager.shared.hasPermission { [invoiceID, invNumber, formattedAmount, nextDateForEscalation] granted in
                guard granted else {
                    print("notifcation  not authorised")
                    return
                }
                NotificationManager.shared.cancel(identifier: "\(invoiceID.uuidString)_escalation")
                if let _ = nextDateForEscalation {
                    NotificationManager.shared.schedule(
                        identifier: "\(invoiceID)_promise",
                        title: "Invoice #\(invNumber) promise broken by client",
                        body: "Invoice #\(invNumber) has a broken payment promise and can be esclated further. Current amount is \(formattedAmount)",
                        fireDate: Calendar.current.date(byAdding: .day, value: 1, to: date) ?? date.addingTimeInterval(60 * 60 * 24)
                    )
                }
               
            
            }
        }
       
    }

    // Call this for Option 2 in your Pause View
    @MainActor func pauseForDispute() {
        guard !hasUsedDisputeFlow else { return }
        self.isPaused = true
        self.pauseReason = .dispute
        self.pauseUntil = nil // No auto-resume date
        self.pausedAt = Date()
        let event = EscalationEvent(
            type: .disputeRaised,
            stage: EscalationStage.paused,
            sentAt: Date(),
            messagePreview: "Dispute raised"
        )
        escalationEvents.append(event)
        AnalyticsManager.shared.capture(
            .disputeCreated,
            screen: .invoiceDetail,
            properties: [
                StaticContent.InvoiceList.emailLabel : UserDefaults.standard.string(forKey: "userEmail") ?? "",
                StaticContent.InvoiceList.screenLabel: StaticContent.InvoiceDetail.screenLabelValue,
                StaticContent.postHogScreenLabel: StaticContent.InvoiceDetail.postHogLabelValue,
            ]
        )
        NotificationManager.shared.cancelAllNotifications(for: self.id)
        
    }
    func resolveDisputeWithPromise(date: Date) {
        self.hasUsedDisputeFlow = true
        self.disputeConsumedAtStage = escalationStage

        self.resolveDisputeAndResumeEscalation()
        AnalyticsManager.shared.capture(
            .disputeResolved,
            screen: .invoiceDetail,
            properties: [
                StaticContent.InvoiceList.emailLabel : UserDefaults.standard.string(forKey: "userEmail") ?? "",
                StaticContent.InvoiceList.screenLabel: StaticContent.InvoiceDetail.screenLabelValue,
                StaticContent.postHogScreenLabel: StaticContent.InvoiceDetail.postHogLabelValue,
            ]
        )

        self.pauseWithPromise(
            until: date,
            source: .clientRequestedExtension
        )
    }

    func resolveDisputeAndResumeEscalation() {
        self.isPaused = false
        self.pauseReason = nil
        self.pauseUntil = nil
        self.pausedAt = nil
        let event = EscalationEvent(
            type: .disputeResolved,
            stage: self.escalationStage,
            sentAt: Date(),
            messagePreview: "Dispute resolved"
            
        )
        AnalyticsManager.shared.capture(
            .disputeResolved,
            screen: .invoiceDetail,
            properties: [
                StaticContent.InvoiceList.emailLabel : UserDefaults.standard.string(forKey: "userEmail") ?? "",
                StaticContent.InvoiceList.screenLabel: StaticContent.InvoiceDetail.screenLabelValue,
                StaticContent.postHogScreenLabel: StaticContent.InvoiceDetail.postHogLabelValue,
            ]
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
        let invoiceID = self.id
        let invNumber = self.invoiceNumber
        let formattedAmount = self.formattedAmount
        let nextDateForEscalation = RecoveryEngine().evaluate(invoice: self).nextAvailableDate
        Task { @MainActor in

            NotificationManager.shared.hasPermission { [invoiceID, invNumber, formattedAmount, nextDateForEscalation] granted in
                guard granted else {
                    print("notifcation  not authorised")
                    return
                }
                if let nextDate = nextDateForEscalation {
                    NotificationManager.shared.schedule(
                        identifier: "\(invoiceID)_escalation",
                        title: "Invoice #\(invNumber) is ready for escalation",
                        body: "Invoice #\(invNumber) with amount \(formattedAmount) is ready for escalation",
                        fireDate: nextDate
                    )
                }
               
            
            }
        }
    }
// need to add delete reason.
     @MainActor func softDelete(reason:ArchiveCategory, note: String?) {
        guard deletedAt == nil else { return }
        NotificationManager.shared.cancelAllNotifications(for: self.id)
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

    @MainActor func markAsPaid() {
        guard paidAt == nil else { return }
        paidAt = Date()
        NotificationManager.shared.cancelAllNotifications(for: self.id)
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

