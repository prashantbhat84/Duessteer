//
//  AnalyticsManager.swift
//  Duesteer
//
//  Created by Prashant Bhat on 20/06/26.
//

import Foundation
import PostHog

enum AnalyticsEvent: String {
    case setupCompleted = "user_onboarded"

    case invoiceListLoaded = "invoice_list_viewed"
    case invoiceDetailsLoaded = "invoice_details_viewed"

    case invoiceCreated = "invoice_created"
    case invoiceMarkedPaid = "invoice_marked_paid"
    case invoiceArchived = "invoice_archived"
    case invoicePaused = "invoice_paused"

    case escalationPreviewed = "escalation_previewed"
    case escalationSent = "escalation_sent"
    case escalationCopied = "escalation_copied"

    case promiseCreated = "promise_created"
    case promiseBroken = "promise_broken"

    case disputeCreated = "dispute_created"
    case disputeResolved = "dispute_resolved"

    case paywallViewed = "paywall_viewed"
    case purchaseStarted = "purchase_started"
    case purchaseCompleted = "purchase_completed"
    case purchaseFailed = "purchase_failed"
    case restorePurchasesTapped = "restore_purchases_tapped"

    case supportTapped = "support_tapped"
    case featureRequest = "feature_request_submitted"
    case bugReport = "bug_report_submitted"
    case pdfExported = "pdf_exported"
    case externalActionViewed = "external_action_viewed"

    case supabaseApiError = "supabase_api_error"

}
enum AnalyticsScreen: String {
    case setup = "setup"
    case invoiceList = "invoice_list"
    case invoiceDetail = "invoice_detail"
    case addInvoice = "add_invoice"
    case emailPreview = "email_preview"
    case paywall = "paywall"
    case settings = "settings"
    case externalAction = "external_action"
    case escalationHistory = "escalation_history"

    var displayName: String {
        switch self {
        case .setup: return "Setup"
        case .invoiceList: return "Invoice List"
        case .invoiceDetail: return "Invoice Detail"
        case .addInvoice: return "Add Invoice"
        case .emailPreview: return "Email Preview"
        case .paywall: return "Paywall"
        case .settings: return "Settings"
        case .externalAction: return "External Action"
        case .escalationHistory: return "Escalation History"
        }
    }
}

final class AnalyticsManager {
    static let shared = AnalyticsManager()

    private init() {}

    func configure() {
        let config = PostHogConfig(
            projectToken: "phc_urV7cSX7eF8yHuYJhBtLKQBtG2VifRD9SdcCwTYkzTVF",
            host: "https://eu.i.posthog.com"
        )

        // Keep these conservative for DueSteer.
        config.personProfiles = .identifiedOnly
        config.captureScreenViews = false
        config.captureElementInteractions = false
        config.sessionReplay = false

        config.setBeforeSend { event in
            let blockedKeys = [
                "client_email",
                "clientEmail",
                "client_name",
                "clientName",
                "invoice_number",
                "invoiceNumber",
                "email_body",
                "emailBody",
                "message_preview",
                "messagePreview",
                "pdf_content",
                "pdfContent",

            ]

            for key in blockedKeys {
                event.properties.removeValue(forKey: key)
            }

            return event
        }

        PostHogSDK.shared.setup(config)
    }

    func identifyUser(email: String) {
        let normalizedEmail =
            email
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        guard !normalizedEmail.isEmpty else { return }

        PostHogSDK.shared.identify(
            normalizedEmail,
            userProperties: [
                "email": normalizedEmail
            ],
            userPropertiesSetOnce: [
                "first_seen_platform": "ios",

                "first_identified_at": ISO8601DateFormatter().string(
                    from: Date()
                ),
            ]
        )
    }

    func capture(
        _ event: AnalyticsEvent,
        screen: AnalyticsScreen? = nil,
        properties: [String: Any] = [:]
    ) {
        var mergedProperties = properties

        if let screen {
            mergedProperties["screen"] = screen.rawValue
            mergedProperties["$screen_name"] = screen.displayName
        }

        PostHogSDK.shared.capture(event.rawValue, properties: mergedProperties)
    }

    func logInfo(
        _ message: String,
        screen: AnalyticsScreen? = nil,
        attributes: [String: Any] = [:]
    ) {
        PostHogSDK.shared.captureLog(
            message,
            level: .info,
            attributes: attributes
        )
    }

    func logError(
        _ message: String,
        screen: AnalyticsScreen? = nil,
        attributes: [String: Any] = [:]
    ) {
        PostHogSDK.shared.captureLog(
            message,
            level: .error,
            attributes: attributes
        )
    }
}
