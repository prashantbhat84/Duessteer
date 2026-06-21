import Foundation
import PostHog

final class AnalyticsManager {
    static let shared = AnalyticsManager()

    private init() {}

    func configure() {
        let projectToken = "YOUR_POSTHOG_PROJECT_TOKEN"
        let host = "https://eu.i.posthog.com"

        let config = PostHogConfig(
            projectToken: projectToken,
            host: host
        )

        config.personProfiles = .identifiedOnly

        // DueSteer handles client/payment/invoice data.
        // Keep automatic capture conservative for launch.
        config.captureScreenViews = false
        config.captureElementInteractions = false
        config.sessionReplay = false

        #if DEBUG
        config.debug = true
        #endif

        PostHogSDK.shared.setup(config)
    }

    func identifyUser(email: String, name: String?) {
        let normalizedEmail = email
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        guard !normalizedEmail.isEmpty else { return }

        var userProperties: [String: Any] = [
            "email": normalizedEmail,
            "user_type": "freelancer",
            "platform": "ios"
        ]

        if let name,
           !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            userProperties["name"] = name
        }

        PostHogSDK.shared.identify(
            normalizedEmail,
            userProperties: userProperties,
            userPropertiesSetOnce: [
                "first_identified_at": ISO8601DateFormatter().string(from: Date())
            ]
        )
    }

    func capture(_ event: String, properties: [String: Any] = [:]) {
        PostHogSDK.shared.capture(event, properties: properties)
    }
}