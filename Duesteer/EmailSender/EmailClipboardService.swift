//
//  EmailClipboardService.swift
//  PayChaser
//
//  Created by Prashant Bhat on 08/05/26.
//


// EmailClipboardService.swift

//import UIKit
//
//final class EmailClipboardService {
//
//    static func copy(_ draft: EmailDraft) {
//
//        let content = """
//        Subject: \(draft.subject)
//
//        \(draft.body)
//        """
//
//        UIPasteboard.general.string = content
//
//        let generator = UINotificationFeedbackGenerator()
//        generator.notificationOccurred(.success)
//    }
//}
import UIKit

final class EmailClipboardService {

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
