//
//  SupportEmailType.swift
//  Duesteer
//
//  Created by Prashant Bhat on 21/06/26.
//


import Foundation
import UIKit

enum SupportEmailType {
    case support
    case featureRequest
    case bugReport

    var subject: String {
        switch self {
        case .support:
            return "DueSteer Support Request"
        case .featureRequest:
            return "DueSteer Feature Request"
        case .bugReport:
            return "DueSteer Bug Report"
        }
    }

    func body(userEmail: String?, appVersion: String) -> String {
        let device = UIDevice.current.model
        let iosVersion = UIDevice.current.systemVersion

        switch self {
        case .support:
            return """
            Hi DueSteer team,

            I need help with:

            

            ---
            User email: \(userEmail ?? "Not available")
            App version: \(appVersion)
            Device: \(device)
            iOS version: \(iosVersion)
            """

        case .featureRequest:
            return """
            Hi DueSteer team,

            I would like to request this feature:

            

            Why this would help me:

            

            ---
            User email: \(userEmail ?? "Not available")
            App version: \(appVersion)
            Device: \(device)
            iOS version: \(iosVersion)
            """

        case .bugReport:
            return """
            Hi DueSteer team,

            I found a bug.

            What happened:

            

            Steps to reproduce:
            1.
            2.
            3.

            Expected result:

            

            Actual result:

            

            ---
            User email: \(userEmail ?? "Not available")
            App version: \(appVersion)
            Device: \(device)
            iOS version: \(iosVersion)
            """
        }
    }
}

final class SupportEmailComposerService {
    static func createDraft(
        type: SupportEmailType,
        supportEmail: String,
        userEmail: String?
    ) -> EmailDraft {
        let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown"

        return EmailDraft(
            recipient: supportEmail,
            subject: type.subject,
            body: type.body(
                userEmail: userEmail,
                appVersion: appVersion
            )
        )
    }
}