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
    private var onSent: () -> Void

    init(subject: String, body: String, to: String, isShowing: Binding<Bool>, onSent: @escaping () -> Void) {
        self.subject = subject
        self.body = body
        self.to = to
        self._isShowing = isShowing
        self.onSent = onSent
    }
    

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let vc = MFMailComposeViewController()
        vc.setSubject(subject)
        vc.setMessageBody(body, isHTML: false)
        vc.setToRecipients([to])
        vc.mailComposeDelegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(isShowing: $isShowing, onSent: onSent)
    }

    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        @Binding var isShowing: Bool
          var onSent:()->Void

        init(isShowing: Binding<Bool>, onSent: @escaping ()->Void) {
            _isShowing = isShowing
            self.onSent = onSent
        }

        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
            isShowing = false
            switch result {
                        case .cancelled:
                            print("User tapped Cancel: Mail discarded.")
                        case .saved:
                            print("User tapped Done: Mail saved to Drafts.")
                        case .sent:
                            print("Success: Mail has been queued/sent.")
                            onSent()
                             
                             
                        case .failed:
                            print("Error: Mail could not be sent. \(error?.localizedDescription ?? "")")
                        @unknown default:
                            break
                        }
            
        }
    }
}
