//
//  AnalyticsManager.swift
//  Duesteer
//
//  Created by Prashant Bhat on 20/06/26.
//

import Foundation
import PostHog

final class AnalyticsManager {
    static let shared = AnalyticsManager()

    private init() {}

    func configure() {
        let config = PostHogConfig(
            projectToken: StaticContent.Analytics.postHogProjectToken,
            host: StaticContent.Analytics.postHogHost
        )

        // Keep these conservative for DueSteer.
        config.personProfiles = .identifiedOnly
        config.captureScreenViews = false
        config.captureElementInteractions = false
        config.sessionReplay = true
        config.sessionReplayConfig.screenshotMode = true
       
       
        


        config.setBeforeSend { event in
            for key in StaticContent.Analytics.blockedPropertyKeys {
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
                StaticContent.Analytics.emailPropertyKey: normalizedEmail,
            ],
            userPropertiesSetOnce: [
                StaticContent.Analytics.firstSeenPlatformKey: StaticContent.Analytics.firstSeenPlatformValue,

                StaticContent.Analytics.firstIdentifiedAtKey: ISO8601DateFormatter().string(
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
            mergedProperties[StaticContent.Analytics.screenPropertyKey] = screen.rawValue
            mergedProperties[StaticContent.Analytics.screenNamePropertyKey] = screen.displayName
        }

        PostHogSDK.shared.capture(event.rawValue, properties: mergedProperties)
    }

    func logInfo(
        _ message: String,
        screen _: AnalyticsScreen? = nil,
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
        screen _: AnalyticsScreen? = nil,
        attributes: [String: Any] = [:]
    ) {
        PostHogSDK.shared.captureLog(
            message,
            level: .error,
            attributes: attributes
        )
    }
}
