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
        case .wontPay: return StaticContent.ArchiveCategory.wontPay
        case .notWorthIt: return StaticContent.ArchiveCategory.notWorthIt
        case .manual: return StaticContent.ArchiveCategory.manual
        case .externalHelpRequired:
            return StaticContent.ArchiveCategory.externalHelpRequired
        }
    }
}
extension ArchiveCategory {
    static var lossReasons: [ArchiveCategory] {
        [
            .wontPay,
            .notWorthIt,
            .manual,
        ]
    }
}

@Model
final class Invoice {
    @Attribute(.unique) var id: UUID
    var clientName: String
    var companyName: String?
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
    var disputeCount: Int = 0
    var brokenPromiseCount: Int = 0

    var disputeConsumedAtStage: EscalationStage? {
        get {
            guard let raw = disputeConsumedAtStageRaw else { return nil }
            return EscalationStage(rawValue: raw)
        }
        set {
            disputeConsumedAtStageRaw = newValue?.rawValue
        }
    }
    var promiseBrokenAt: Date? {
        guard let promisedPaymentDate else { return nil }

        return Calendar.current.date(
            byAdding: .day,
            value: 1,
            to: promisedPaymentDate
        )
    }

    /// Fire date for the "promise broken" notification.
    ///
    /// The promise is considered broken the day after the promised payment
    /// date. If the promised date carries a midnight time component the raw
    /// broken date lands at 00:00, which is a poor moment to alert the user, so
    /// the notification is pinned to 9:00 AM on the broken day — consistent with
    /// the overdue-invoice notification convention.
    static func promiseBrokenNotificationDate(
        for promisedPaymentDate: Date
    ) -> Date {
        let calendar = Calendar.current
        let brokenDay = calendar.date(
            byAdding: .day,
            value: 1,
            to: promisedPaymentDate
        ) ?? promisedPaymentDate.addingTimeInterval(60 * 60 * 24)

        return calendar.date(
            bySettingHour: 9,
            minute: 0,
            second: 0,
            of: brokenDay
        ) ?? brokenDay
    }

    func isPromiseBroken(at now: Date = Date()) -> Bool {
        guard let promiseBrokenAt else { return false }

        return now >= promiseBrokenAt
            && paidAt == nil
            && deletedAt == nil
    }

    var hasBrokenPromise: Bool {
        isPromiseBroken()
    }
    var hasResolvedDisputeAtCurrentStage: Bool {
        guard hasUsedDisputeFlow,
            let disputeStage = disputeConsumedAtStage
        else {
            return false
        }

        return disputeStage == escalationStage
    }

    var isBrokenPromiseAfterResolvedDispute: Bool {
        hasBrokenPromise
            && promisedPaymentDate != nil
            && hasResolvedDisputeAtCurrentStage
    }

    func resumeExpiredPromiseIfNeeded(now: Date = Date()) -> Bool {
        guard isPaused,
            pauseReason == .clientRequestedExtension,
            isPromiseBroken(at: now)
        else {
            return false
        }
        let missedAt = promiseBrokenAt ?? now

        let event = EscalationEvent(
            type: .paymentPromiseMissed,
            stage: escalationStage,
            sentAt: missedAt,
            invoice: self
        )

        escalationEvents.append(event)
        brokenPromiseCount += 1

        // Resume normal escalation flow.
        isPaused = false
        pauseReason = nil
        pauseUntil = nil
        pausedAt = nil

        AnalyticsManager.shared.capture(
            .promiseBroken,
            screen: .invoiceDetail,
            properties: [
                StaticContent.InvoiceList.emailLabel:
                    UserDefaults.standard.string(
                        forKey: StaticContent.InvoiceList.userEmailDefaultsKey
                    ) ?? ""
            ]
        )

        return true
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
        return StaticContent.ArchiveCategory.archivedDisplayText(
            categoryDisplayName: archiveCategory.displayName
        )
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
            let config = EscalationConfigStore.shared
            switch self {
            case .newClient:  // Normal (N) Table
                return config.newClientCoolDown
            case .paysOnTime:  // Patient (P) Table
                return config.paysOnTimeClientCoolDown
            case .paysLate:  // Decisive (D) Table
                return config.paysLateClientCoolDown
            case .hardToReach:  // High Priority (H) Table
                return config.hardToReachClientCoolDown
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
        self.promisedPaymentDate = date
        let event = EscalationEvent(
            type: .paused,
            sentAt: Date(),
            messagePreview: StaticContent.Invoice.pausedUntilPromiseMessage(
                dateText: date.formatted(date: .abbreviated, time: .omitted)
            )
        )
        escalationEvents.append(event)
        let invoiceID = self.id
        let invNumber = self.invoiceNumber
        let formattedAmount = self.formattedAmount
        let nextDateForEscalation = RecoveryEngine().evaluate(invoice: self)
            .nextAvailableDate
        Task { @MainActor in

            NotificationManager.shared.hasPermission {
                [invoiceID, invNumber, formattedAmount, nextDateForEscalation]
                granted in
                guard granted else {
                    print(StaticContent.Invoice.notificationPermissionDeniedLog)
                    return
                }
                NotificationManager.shared.cancel(
                    identifier: StaticContent.Invoice
                        .escalationNotificationIdentifier(invoiceID: invoiceID)
                )
                if nextDateForEscalation != nil {
                    NotificationManager.shared.schedule(
                        identifier: StaticContent.Invoice
                            .promiseNotificationIdentifier(
                                invoiceID: invoiceID
                            ),
                        title: StaticContent.Invoice
                            .promiseBrokenNotificationTitle(
                                invoiceNumber: invNumber
                            ),
                        body: StaticContent.Invoice
                            .promiseBrokenNotificationBody(
                                invoiceNumber: invNumber,
                                formattedAmount: formattedAmount
                            ),
                        fireDate: Invoice.promiseBrokenNotificationDate(
                            for: date
                        ),
                        invoiceId: invoiceID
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
            messagePreview: StaticContent.Invoice.paymentPromisedMessage(
                dateText: date.formatted(date: .abbreviated, time: .omitted)
            )
        )

        AnalyticsManager.shared.capture(
            .promiseCreated,
            screen: .invoiceDetail,
            properties: [
                StaticContent.InvoiceList.emailLabel: UserDefaults.standard
                    .string(
                        forKey: StaticContent.InvoiceList.userEmailDefaultsKey
                    ) ?? "",
                StaticContent.InvoiceList.screenLabel: StaticContent
                    .InvoiceDetail.screenLabelValue,
                StaticContent.postHogScreenLabel: StaticContent.InvoiceDetail
                    .postHogLabelValue,
            ]
        )
        escalationEvents.append(event)
        let invoiceID = self.id
        let invNumber = self.invoiceNumber
        let formattedAmount = self.formattedAmount
        let nextDateForEscalation = RecoveryEngine().evaluate(invoice: self)
            .nextAvailableDate
        Task { @MainActor in

            NotificationManager.shared.hasPermission {
                [invoiceID, invNumber, formattedAmount, nextDateForEscalation]
                granted in
                guard granted else {
                    print(StaticContent.Invoice.notificationPermissionDeniedLog)
                    return
                }
                NotificationManager.shared.cancel(
                    identifier: StaticContent.Invoice
                        .escalationNotificationIdentifier(invoiceID: invoiceID)
                )
                if nextDateForEscalation != nil {
                    NotificationManager.shared.schedule(
                        identifier: StaticContent.Invoice
                            .promiseNotificationIdentifier(
                                invoiceID: invoiceID
                            ),
                        title: StaticContent.Invoice
                            .promiseBrokenNotificationTitle(
                                invoiceNumber: invNumber
                            ),
                        body: StaticContent.Invoice
                            .promiseBrokenNotificationBody(
                                invoiceNumber: invNumber,
                                formattedAmount: formattedAmount
                            ),
                        fireDate: Invoice.promiseBrokenNotificationDate(
                            for: date
                        ),
                        invoiceId: invoiceID
                    )
                }

            }
        }

    }
    func resolveDisputeWithPromise(date: Date) {
        resolveDisputeAndResumeEscalation()

        pauseWithPromise(
            until: date,
            source: .clientRequestedExtension
        )
    }

    func resolveDisputeAndResumeEscalation() {
        guard isPaused,
            pauseReason == .dispute
        else {
            return
        }

        // Preserve where the dispute was resolved so the next email
        // can acknowledge that context.
        hasUsedDisputeFlow = true
        disputeConsumedAtStage = escalationStage
        disputeCount += 1

        isPaused = false
        pauseReason = nil
        pauseUntil = nil
        pausedAt = nil

        let event = EscalationEvent(
            type: .disputeResolved,
            stage: escalationStage,
            sentAt: Date(),
            messagePreview: StaticContent.Invoice.disputeResolvedEventMessage,
            invoice: self
        )

        escalationEvents.append(event)

        AnalyticsManager.shared.capture(
            .disputeResolved,
            screen: .invoiceDetail,
            properties: [
                StaticContent.InvoiceList.emailLabel:
                    UserDefaults.standard.string(
                        forKey: StaticContent.InvoiceList.userEmailDefaultsKey
                    ) ?? "",
                StaticContent.InvoiceList.screenLabel:
                    StaticContent.InvoiceDetail.screenLabelValue,
                StaticContent.postHogScreenLabel:
                    StaticContent.InvoiceDetail.postHogLabelValue,
            ]
        )
    }

    // Call this for Option 2 in your Pause View
    @MainActor func pauseForDispute() {
        // A fresh dispute must not inherit the previous dispute's
        // "resolved at this stage" context, otherwise email templates
        // would word the active dispute as already resolved.
        self.hasUsedDisputeFlow = false
        self.disputeConsumedAtStage = nil
        self.isPaused = true
        self.pauseReason = .dispute
        self.pauseUntil = nil  // No auto-resume date
        self.pausedAt = Date()
        let event = EscalationEvent(
            type: .disputeRaised,
            stage: EscalationStage.paused,
            sentAt: Date(),
            messagePreview: StaticContent.Invoice.disputeRaisedEventMessage
        )
        escalationEvents.append(event)
        AnalyticsManager.shared.capture(
            .disputeCreated,
            screen: .invoiceDetail,
            properties: [
                StaticContent.InvoiceList.emailLabel: UserDefaults.standard
                    .string(
                        forKey: StaticContent.InvoiceList.userEmailDefaultsKey
                    ) ?? "",
                StaticContent.InvoiceList.screenLabel: StaticContent
                    .InvoiceDetail.screenLabelValue,
                StaticContent.postHogScreenLabel: StaticContent.InvoiceDetail
                    .postHogLabelValue,
            ]
        )
        NotificationManager.shared.cancelAllNotifications(for: self.id)

    }
    //    func resolveDisputeWithPromise(date: Date) {
    //        self.hasUsedDisputeFlow = true
    //        self.disputeConsumedAtStage = escalationStage
    //
    //        self.resolveDisputeAndResumeEscalation()
    //        AnalyticsManager.shared.capture(
    //            .disputeResolved,
    //            screen: .invoiceDetail,
    //            properties: [
    //                StaticContent.InvoiceList.emailLabel : UserDefaults.standard.string(forKey: StaticContent.InvoiceList.userEmailDefaultsKey) ?? "",
    //                StaticContent.InvoiceList.screenLabel: StaticContent.InvoiceDetail.screenLabelValue,
    //                StaticContent.postHogScreenLabel: StaticContent.InvoiceDetail.postHogLabelValue,
    //            ]
    //        )
    //
    //        self.pauseWithPromise(
    //            until: date,
    //            source: .clientRequestedExtension
    //        )
    //    }

    //    func resolveDisputeAndResumeEscalation() {
    //        self.isPaused = false
    //        self.pauseReason = nil
    //        self.pauseUntil = nil
    //        self.pausedAt = nil
    //        let event = EscalationEvent(
    //            type: .disputeResolved,
    //            stage: self.escalationStage,
    //            sentAt: Date(),
    //            messagePreview: StaticContent.Invoice.disputeResolvedEventMessage
    //
    //        )
    //        AnalyticsManager.shared.capture(
    //            .disputeResolved,
    //            screen: .invoiceDetail,
    //            properties: [
    //                StaticContent.InvoiceList.emailLabel : UserDefaults.standard.string(forKey: StaticContent.InvoiceList.userEmailDefaultsKey) ?? "",
    //                StaticContent.InvoiceList.screenLabel: StaticContent.InvoiceDetail.screenLabelValue,
    //                StaticContent.postHogScreenLabel: StaticContent.InvoiceDetail.postHogLabelValue,
    //            ]
    //        )
    //        escalationEvents.append(event)
    //    }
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

    /// Timestamp of the most recent event in the log (escalation sent, paused,
    /// archived, promise broken, etc.) — unlike `lastEscalationSentAt`, which
    /// only tracks escalation sends and drives RecoveryEngine cooldown math.
    var lastActivityAt: Date? {
        escalationEvents.map(\.sentAt).max()
    }

    var escalationStage: EscalationStage {
        get {
            EscalationStage(rawValue: escalationStageRaw) ?? .awaitingPayment
        }
        set { escalationStageRaw = newValue.rawValue }
    }
    var paidAtDisplay: String {
        guard let paidAt = paidAt else { return "" }
        return StaticContent.Invoice.paidOnMessage(
            dateText: paidAt.formatted(date: .long, time: .omitted)
        )
    }

    init(
        id: UUID = UUID(),
        clientName: String,
        companyName: String? = nil,
        invoiceNumber: String,
        amount: Double,
        clientEmail: String,
        currency: String,
        createdAt: Date = Date(),
        dueDate: Date,
        gracePeriod: Int = 0,
        clientType: ClientType = .newClient
    ) {
        self.id = id
        self.clientName = clientName
        self.companyName = companyName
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
        let isConsumingBrokenPromise = isPromiseBroken(at: now)

        escalationStage = next
        lastEscalationSentAt = now

        if isConsumingBrokenPromise {
            isPaused = false
            pauseReason = nil
            pauseUntil = nil
            pausedAt = nil
            promisedPaymentDate = nil
        }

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

            formalDemandDeadline = formalDemandPaymentDeadline(
                from: now
            )
        }
        let invoiceID = self.id
        let invNumber = self.invoiceNumber
        let formattedAmount = self.formattedAmount
        let nextDateForEscalation = RecoveryEngine().evaluate(invoice: self)
            .nextAvailableDate

        // After the formal demand, the next date is the external action
        // deadline, not another escalation.
        let notificationTitle: String
        let notificationBody: String
        if next == .formalDemandLetter {
            notificationTitle = StaticContent.Invoice
                .externalActionReadyNotificationTitle(invoiceNumber: invNumber)
            notificationBody = StaticContent.Invoice
                .externalActionReadyNotificationBody(invoiceNumber: invNumber)
        } else {
            notificationTitle = StaticContent.Invoice
                .escalationReadyNotificationTitle(invoiceNumber: invNumber)
            notificationBody = StaticContent.Invoice
                .escalationReadyNotificationBody(
                    invoiceNumber: invNumber,
                    formattedAmount: formattedAmount
                )
        }

        Task { @MainActor in

            NotificationManager.shared.hasPermission {
                [invoiceID, notificationTitle, notificationBody, nextDateForEscalation]
                granted in
                guard granted else {
                    AnalyticsManager.shared.logError(StaticContent.Invoice.notificationPermissionDeniedLog)
                    return
                }
                if let nextDate = nextDateForEscalation {
                    NotificationManager.shared.schedule(
                        identifier: StaticContent.Invoice
                            .escalationNotificationIdentifier(
                                invoiceID: invoiceID
                            ),
                        title: notificationTitle,
                        body: notificationBody,
                        fireDate: nextDate,
                        invoiceId: invoiceID
                    )
                }

            }
        }
    }
    // need to add delete reason.
    @MainActor func softDelete(reason: ArchiveCategory, note: String?) {
        guard deletedAt == nil else { return }
        NotificationManager.shared.cancelAllNotifications(for: self.id)
        deletedAt = Date()
        self.archiveCategory = reason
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
            messagePreview: StaticContent.AddInvoice
                .addInvoiceCreatedEventMessage(
                    clientName: displayName,
                    formattedAmount: formattedAmount
                )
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

    /// Preferred display name: the organization/company when present,
    /// otherwise the client's name.
    var displayName: String {
        if let companyName, !companyName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return companyName
        }
        return clientName
    }
}

/// Runtime source of truth for per-client escalation cool-down intervals.
///
/// Seeded with the historical hardcoded defaults so escalation math stays
/// correct before remote config loads, then overwritten by values fetched
/// from Supabase via `AppConfigViewModel.load(config:)`.
final class EscalationConfigStore: @unchecked Sendable {
    static let shared = EscalationConfigStore()
    private init() {}

    var newClientCoolDown = 3
    var paysOnTimeClientCoolDown = 5
    var paysLateClientCoolDown = 2
    var hardToReachClientCoolDown = 1
}

