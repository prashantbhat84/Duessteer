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
            return StaticContent.SupportEmail.supportRequestSubject
        case .featureRequest:
            return StaticContent.SupportEmail.featureRequestSubject
        case .bugReport:
            return StaticContent.SupportEmail.bugReportSubject
        }
    }

    func body(userEmail: String?, appVersion: String) -> String {
        let device = UIDevice.current.model
        let iosVersion = UIDevice.current.systemVersion

        switch self {
        case .support:
            return StaticContent.SupportEmail.supportRequestBody(
                userEmail: userEmail,
                appVersion: appVersion,
                device: device,
                iosVersion: iosVersion
            )

        case .featureRequest:
            return StaticContent.SupportEmail.featureRequestBody(
                userEmail: userEmail,
                appVersion: appVersion,
                device: device,
                iosVersion: iosVersion
            )

        case .bugReport:
            return StaticContent.SupportEmail.bugReportBody(
                userEmail: userEmail,
                appVersion: appVersion,
                device: device,
                iosVersion: iosVersion
            )
        }
    }

    /// HTML variant of `body(userEmail:appVersion:)` with the
    /// keep-subject note in bold, for the mail composer.
    func htmlBody(userEmail: String?, appVersion: String) -> String {
        let note = StaticContent.SupportEmail.keepSubjectNote
        return body(userEmail: userEmail, appVersion: appVersion)
            .replacingOccurrences(of: note, with: "<b>\(note)</b>")
            .replacingOccurrences(of: "\n", with: "<br>")
    }
}

final class SupportEmailComposerService {
    static func createDraft(
        type: SupportEmailType,
        supportEmail: String,
        userEmail: String?
    ) -> EmailDraft {
        let appVersion = Bundle.main.infoDictionary?[StaticContent.settings.version] as? String ?? StaticContent.unknown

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