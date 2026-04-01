//
//  Invoice+Debug.swift
//  PayChaser
//

#if DEBUG
    import Foundation

    extension Invoice {
        /// Factory used only by EscalationDebugView
        static func makeTestInvoice(
            stage: EscalationStage,
            daysFromDueDate: Int,
            gracePeriodDays: Int,
            paid: Bool,
            lastEscalationDaysAgo: Int?,
            formalDeadlineDaysFromNow: Int?
        ) -> Invoice {
            let now = Date()

            // MARK: Due Date Simulation

            // negative daysFromDueDate → future invoice
            // positive daysFromDueDate → overdue invoice
            let dueDate = Calendar.current.date(
                byAdding: .day,
                value: -daysFromDueDate,
                to: now
            )!

            let invoice = Invoice(
                clientName: "Debug Client",
                invoiceNumber: UUID().uuidString,
                amount: 1000,
                clientEmail: "debug@test.com",
                currency: "USD",
                createdAt: now,
                dueDate: dueDate,
                gracePeriod: gracePeriodDays
            )

            // MARK: Stage

            invoice.escalationStage = stage

            // MARK: Paid Simulation

            if paid {
                invoice.paidAt = now
            }

            // MARK: Last Escalation Simulation

            if let days = lastEscalationDaysAgo {
                invoice.lastEscalationSentAt = Calendar.current.date(
                    byAdding: .day,
                    value: -days,
                    to: now
                )

            } else {
                // Never escalated
                invoice.lastEscalationSentAt = nil
            }

            // MARK: Formal Demand Deadline Simulation

            if let offset = formalDeadlineDaysFromNow {
                invoice.formalDemandDeadline = Calendar.current.date(
                    byAdding: .day,
                    value: offset,
                    to: now
                )
            }

            return invoice
        }
    }

#endif
