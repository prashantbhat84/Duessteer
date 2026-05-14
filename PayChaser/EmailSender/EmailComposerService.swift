//
//  EmailComposerService.swift
//  PayChaser
//
//  Created by Prashant Bhat on 08/05/26.
//


// EmailComposerService.swift

import SwiftData

final class EmailComposerService {

    static func createDraft(
        invoice: Invoice,
        recoveryState: RecoveryState?,
        context: ModelContext
    ) -> EmailDraft? {

        guard let recoveryState else { return nil }

        guard let email = PayChaser.buildEmail(
            state: recoveryState,
            invoice: invoice,
            senderName: "test"
        ) else {
            return nil
        }

        return EmailDraft(
            recipient: invoice.clientEmail,
            subject: email.subject,
            body: email.body
        )
    }
}
