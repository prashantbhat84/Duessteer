//
//  EmailTemplate.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//
import Foundation

struct EmailTemplate {
    var subject: String
    var opener: String
    var body: String
    var cta: String


    func render(invoice: Invoice, state: RecoveryState, senderName: String? = nil) -> EmailContent {

        func process(_ text: String) -> String {
            return text
                .replacingOccurrences(of: "#{invoiceId}", with: invoice.invoiceNumber)
                .replacingOccurrences(of: "{clientName}", with: invoice.clientName)
                .replacingOccurrences(of: "{amount}", with: invoice.formattedAmount)
                .replacingOccurrences(of: "{daysOverdue}", with: "\(state.daysOverdue)")
        }

        let processedSubject = process(subject)
        let processedOpener = process(opener)
        let processedBody = process(body)
        let processedCTA = process(cta)

        let signatureName = senderName ?? ""

        let fullBody = """
        \(processedOpener)
        
        \(processedBody)
        
        \(processedCTA)
        
        Regards,
        \(senderName ?? "")
        
        """

        return EmailContent(
            subject: processedSubject,
            body: fullBody
        )
    }
}
