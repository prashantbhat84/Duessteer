//
//  EmailSender.swift
//  PayChaser
//
//  Created by Prashant Bhat on 08/05/26.
//


// EmailSender.swift

import MessageUI

final class EmailSender {

    static func canSendMail() -> Bool {
        MFMailComposeViewController.canSendMail()
    }
}