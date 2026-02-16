//
//  MailComposerView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 16/02/26.
//

import SwiftUI
import MessageUI

struct MailComposerView: UIViewControllerRepresentable {
    
    var recipient: String
    var subject: String
    var body: String
    var onResult: (MFMailComposeResult) -> Void
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onResult: onResult)
    }
    
    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let vc = MFMailComposeViewController()
        vc.mailComposeDelegate = context.coordinator
        
        vc.setToRecipients([recipient])
        vc.setSubject(subject)
        vc.setMessageBody(body, isHTML: false)
        
        return vc
    }
    
    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {}
    
    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        
        var onResult: (MFMailComposeResult) -> Void
        
        init(onResult: @escaping (MFMailComposeResult) -> Void) {
            self.onResult = onResult
        }
        
        func mailComposeController(
            _ controller: MFMailComposeViewController,
            didFinishWith result: MFMailComposeResult,
            error: Error?
        ) {
            controller.dismiss(animated: true)
            onResult(result)
        }
    }
}
