//
//  StaticContentString.swift
//  PayChaser
//
//  Created by Prashant Bhat on 07/03/26.
//

import Foundation

enum StaticContent {
    /// navigationText
    enum Navigation {
        static let InvoiceTitle = "Invoices"
        static let AddInvoiceTitle = "Add Invoice"
    }

    // common strings
    static let title = "DueSteer"
    static let mainMessage = "Take Control of\nOverdue Payments"
    static let secondaryMessage =
        "Set up your account to start tracking overdue invoices and sending professional payment reminders."
    static let emailPurposeMessage = """
            Name: Your name appears in reminders sent to clients.
            Email: Used for support, account updates,and occasional product updates.
        """
    static let continueButton = "Continue"
    static let placeHolderContent = "Your Name"
    static let checkmarkCircleIcon = "checkmark.circle"

    /// No Invoice Screen
    enum NoInvoices {
        static let noInvoiceTitle = "No Invoices Found"
        static let noInvoiceMessage =
            "Add your first invoice to stat tracking payments."
        static let noInvoiceActionButton = "Add Invoice"
    }

    /// Add Invoice Screen
    enum AddInvoice {
        static let clientDetails = "Client Details"
        static let invoiceDetails = "Invoice Details"
        static let clientName = "Client Name"
        static let required = "name@company.com"
        static let clientEmail = "Client Email (for follow-ups)"
        static let invoiceNumber = "Invoice Number"
        static let invoiceNumberPlaceHolderText = "INV-001"
        static let invoiceDate = "Invoice Due Date"
        static let gracePeriod = "Start follow-ups after"
        static let addInvoiceButton = "Save & Track"
        static let cancelButton = "Cancel"
        static let saveButton = "Save"
        static let successMessage = "Invoice added successfully"
        static let errorMessage = "Failed to add invoice"
        static let successTitle = "Success"
        static let errorTitle = "Error"
        static let defaultCurrency = "USD"
        static let amount = "Amount"
        static let amountPlaceHolderText = "0.00"
        static let archivedInvoiceMessage = "Invoice Archived"
        static let paidInvoiceMessage = "Payment received"
        static let editedInvoiceMessage = "Invoice edited"
        static let paymentBehaviour = "Payment behavior"
        static let helperTextforPaymentBehavior = "Helps suggest follow-ups"
        static let days = "days"
        static func addInvoiceCreatedEventMessage(
            clientName: String,
            formattedAmount _: String
        ) -> String {
            return "Invoice created for \(clientName)"
        }
    }

    /// Invoice List Screen
    enum InvoiceList {
        static let activeInvoices = "Active Invoices"
        static let archivedInvoices = "Archived Invoices"
        static let archiveInvoiceButton = "Archive Invoice"
        static let markAsPaidButton = "Mark as Paid"
        static let archiveInvoiceIcon = "archivebox"
        static let invoiceMarkedComplete = "Paid"
        static let invoiceArchived = "Archived"
    }

    /// individual row component
    enum RowView {
        static let archived = "Archived"
        static let daysOverDue = "days overdue"
        static let next = "Next: "
        static let stageCompleted = "Stage: Completed"
        static let stage = "Stage: "
        static let awaitingPayment = "No reminders sent"
        static let friendlyReminder = "Friendly reminder sent"
        static let firmReminder = "Firm reminder sent"
        static let finalNotice = "Final Notice Sent"
        static let formalDemandLetter = "Formal Demand Issued"
        static let externalAction = "External Action Suggested"
    }

    /// filter empty state view component
    enum FilterEmptyState {
        static let all = "No invoices found."
        static let overdue =
            "No paused escalation invoices. Once paused you can view them here."
        static let paid =
            "No closed invoices Your paid and archived invoices will appear here."
        static let createInvoice =
            "Create an invoice to start tracking payments."
        static let allInvoices = ""
        static let paidInvoices = "Paid invoices will appear here."
        static let docText = "doc.text"
        static let checkmarkShield = "checkmark.shield"
        static let activeInvoicesLabel = "Active"
        static let pausedInvoicesLabel = "Paused"
        static let completedInvoicesLabel = "Completed2"
    }

    /// invoice detail screen
    enum InvoiceDetail {
        static let startEscalation = "Start Escalation Plan"
        static let continueEscalation = "Continue "
        static let viewEscalation = "View Escalation"
        static let escalationButtonTitleIcon = "paperplane.fill"
        static let proceedToExternalAction = "Escalate beyond Formal Demand"
        static let proceedToExternalActionIcon = "exclamationmark.triangle.fill"
        static let escalationHistory = "Escalation History"
        static let escalationHistoryIcon = "clock.arrow.circlepath"
        static let editInvoice = "Edit Invoice"
        static let invoiceDetailsTitle = "Invoice"
        static let areYouSure = "Are you sure?"
        static let invoiceNumber = "Invoice #"
        static let pauseEscalationButtonTitle = "Pause Escalation"
        static let pauseReasonClientRequest = "Client requested  time to pay"
        static let pauseReasonDispute = "Invoice is under dispute"
        static let pauseReasonManual = "Manual"
        static let pauseReasonInternalHold = "Internal hold on invoice"
        static let pauseReasonClientRequestShortLabel = "Payment extension"
        static let pauseReasonDisputeShortLabel = "Dispute"
        static let pauseReasonManualShortLabel = "Paused"
        static let pauseReasonInternalHoldShortLabel = "Internal hold"
    }

    /// will be deleted later
    enum EditInvoice {
        static let client = "Client"
    }

    enum EscalationLadder {
        static let escalation = "Escalation"
        static let invoiceNumber = "Invoice #"
        static let formattedAmount = "formattedAmount"
        static let daysOverdue = "days overdue"
        static let friendlyReminder = "Friendly Reminder"
        static let firmReminder = "Firm Reminder"
        static let finalNotice = "Final Notice"
        static let formalDemandLetter = "Formal Demand Letter"
        static let escalationCompleted = "Escalation Completed"
        static let allStructuredRemindersSent =
            "All structured reminders have been sent"
        static let seekProfessionalAssistance = "Seek Professional Assistance"
        static let nextSteps = "Next Steps"
        static let sendFriendlyReminder = "Send Friendly Reminder"
        static let sendFirmReminder = "Send Firm Reminder"
    }

    enum EscalationEvent {
        static let sent = "Sent"
        static let escalation = "Escalation"
        static let invoiceMarkedAsPaid = "Marked as Paid"
        static let invoiceArchived = "Invoice Archived"
        static let invoiceCreated = "Invoice Created"
        static let invoiceEdited = "Invoice Edited"
        static let invoiceEscalationPaused = "Escalation Paused"
        static let invoiceEscalationResumed = "Escalation Resumed"
        static let promiseToPay = "Promise to Pay"
        static let disputeRaised = "Dispute Raised"
        static let disputeResolved = "Dispute Resolved"
    }

    enum EscalationStage {
        static let awaitingPayment = "Awaiting Payment"
        static let externalAction = "External Action"
        static let formalDemandLetter = "Formal Demand Letter"
        static let paid = "Paid"
        static let paused = "Invoice escalation paused"
    }

}
