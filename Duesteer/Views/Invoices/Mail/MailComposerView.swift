//
//  MailComposerView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 16/02/26.
//

import MessageUI
import SwiftUI

struct MailView: UIViewControllerRepresentable {
    let subject: String
    let body: String
    let to: String
    @Binding var isShowing: Bool
    private var onFinish: (EmailActionResult) -> Void

    init(
        subject: String,
        body: String,
        to: String,
        isShowing: Binding<Bool>,
        onFinish: @escaping (EmailActionResult) -> Void
    ) {
        self.subject = subject
        self.body = body
        self.to = to
        _isShowing = isShowing
        self.onFinish = onFinish
    }

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let vc = MFMailComposeViewController()
        vc.setSubject(subject)
        vc.setMessageBody(body, isHTML: false)
        vc.setToRecipients([to])
        vc.mailComposeDelegate = context.coordinator
        return vc
    }

    func updateUIViewController(
        _: MFMailComposeViewController,
        context _: Context
    ) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(isShowing: $isShowing, onFinish: onFinish)
    }

    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        @Binding var isShowing: Bool
        var onFinish: (EmailActionResult) -> Void

        init(
            isShowing: Binding<Bool>,
            onFinish: @escaping (EmailActionResult) -> Void
        ) {
            _isShowing = isShowing
            self.onFinish = onFinish
        }

        func mailComposeController(
            _: MFMailComposeViewController,
            didFinishWith result: MFMailComposeResult,
            error: Error?
        ) {
            isShowing = false
            var actionResult: EmailActionResult
            switch result {
            case .cancelled:
                actionResult = .cancelled
            case .saved:
                actionResult = .saved
            case .sent:
                actionResult = .sent
            case .failed:
                actionResult = .failed
                print(
                    "Error: Mail could not be sent. \(error?.localizedDescription ?? "")"
                )
            @unknown default:
                actionResult = .idle
            }
            onFinish(actionResult)
        }
    }
}
