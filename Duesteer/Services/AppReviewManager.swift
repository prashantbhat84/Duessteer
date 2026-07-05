import Foundation

/// Decides when to ask for an App Store review after a mark-as-paid action.
@MainActor
final class AppReviewManager {
    static let shared = AppReviewManager()

    private static let cooldownDays = 120

    private let defaults: UserDefaults
    private let calendar = Calendar.current

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// Call only after a mark-as-paid save succeeded.
    func shouldRequestReview(for invoice: Invoice, now: Date = Date()) -> Bool {
        guard isOverdue(invoice, now: now) else { return false }
        guard hasSentEscalation(invoice) else { return false }
        guard !attemptedWithinCooldown(now: now) else { return false }
        guard !attemptedForCurrentVersion() else { return false }
        return true
    }

    /// "Attempted" = we called requestReview; Apple decides visibility.
    func recordAttempt(now: Date = Date()) {
        defaults.set(now, forKey: StaticContent.AppReview.lastRequestDateKey)
        defaults.set(currentAppVersion, forKey: StaticContent.AppReview.lastRequestVersionKey)
    }

    // Mirrors RecoveryEngine.calculateDaysOverdue (private there, so inlined).
    private func isOverdue(_ invoice: Invoice, now: Date) -> Bool {
        let dueDate = calendar.startOfDay(for: invoice.dueDate)
        guard let graceDeadline = calendar.date(
            byAdding: .day,
            value: invoice.gracePeriod,
            to: dueDate
        ) else { return false }
        return calendar.startOfDay(for: now) > graceDeadline
    }

    private func hasSentEscalation(_ invoice: Invoice) -> Bool {
        invoice.lastEscalationSentAt != nil
            || invoice.escalationEvents.contains { $0.type == .escalation }
    }

    private func attemptedWithinCooldown(now: Date) -> Bool {
        guard let last = defaults.object(
            forKey: StaticContent.AppReview.lastRequestDateKey
        ) as? Date else { return false }
        let days = calendar.dateComponents([.day], from: last, to: now).day ?? 0
        return days < Self.cooldownDays
    }

    private func attemptedForCurrentVersion() -> Bool {
        guard let stored = defaults.string(
            forKey: StaticContent.AppReview.lastRequestVersionKey
        ) else { return false }
        return stored == currentAppVersion
    }

    private var currentAppVersion: String {
        Bundle.main.infoDictionary?[StaticContent.settings.version] as? String ?? ""
    }
}
