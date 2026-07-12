//
//  EmailTemplate.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//
import Foundation

let formalDemandDeadlineDays = 7

func formalDemandPaymentDeadline(
    from date: Date = Date(),
    calendar: Calendar = .current
) -> Date {
    let sentDay = calendar.startOfDay(for: date)

    return calendar.date(
        byAdding: .day,
        value: formalDemandDeadlineDays,
        to: sentDay
    ) ?? date
}

func formalDemandExternalActionDate(
    from paymentDeadline: Date,
    calendar: Calendar = .current
) -> Date {
    let deadlineDay = calendar.startOfDay(for: paymentDeadline)

    guard let followingDay = calendar.date(
        byAdding: .day,
        value: 1,
        to: deadlineDay
    ) else {
        return paymentDeadline
    }

    return calendar.date(
        bySettingHour: 9,
        minute: 0,
        second: 0,
        of: followingDay
    ) ?? followingDay
}

struct EmailTemplate {
    var subject: String
    var opener: String
    var body: String
    var cta: String

    func render(invoice: Invoice, state: RecoveryState, senderName: String? = nil) -> EmailContent {
        func process(_ text: String) -> String {
            let paymentDeadline = invoice.formalDemandDeadline ?? formalDemandPaymentDeadline()

            return text
                .replacingOccurrences(
                    of: "#{invoiceId}",
                    with: invoice.invoiceNumber
                )
                .replacingOccurrences(
                    of: "{clientName}",
                    with: invoice.clientName
                )
                .replacingOccurrences(
                    of: "{amount}",
                    with: invoice.formattedAmount
                )
                .replacingOccurrences(
                    of: "{daysOverdue}",
                    with: "\(state.daysOverdue)"
                )
                .replacingOccurrences(
                    of: "{dueDate}",
                    with: invoice.dueDate.formatted(
                        date: .long,
                        time: .omitted
                    )
                )
                .replacingOccurrences(
                    of: "{deadlineDays}",
                    with: "\(formalDemandDeadlineDays)"
                )
                .replacingOccurrences(
                    of: "{paymentDeadline}",
                    with: paymentDeadline.formatted(
                        date: .long,
                        time: .omitted
                    )
                )
        }

        let processedSubject = process(subject)
        let processedOpener = process(opener)
        let processedBody = process(body)
        let processedCTA = process(cta)

        _ = senderName ?? ""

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
