//
//  EmailClipboardService.swift
//  PayChaser
//
//  Created by Prashant Bhat on 08/05/26.
//

// EmailClipboardService.swift
import UIKit

enum EmailClipboardService {
    static func copy(_ draft: EmailDraft) {
        let content = """
        To: \(draft.recipient)
        Subject: \(draft.subject)

        \(draft.body)
        """

        UIPasteboard.general.string = content

        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}
