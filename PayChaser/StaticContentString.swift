//
//  StaticContentString.swift
//  PayChaser
//
//  Created by Prashant Bhat on 07/03/26.
//

import Foundation

enum StaticContent {
    //navigationText
    enum Navigation{
        static let InvoiceTitle = "Invoices"
        static let AddInvoiceTitle = "Add Invoice"
    }
    // common strings
    static let title = "Invoice Reminder"
    static let mainMessage = "Take Control of\nOverdue Payments"
    static let secondaryMessage = "Set up your Sender name for escalation emails"
    static let continueButton = "Continue"
    static let placeHolderContent = "Your Name"
    static let checkmarkCircleIcon = "checkmark.circle"
    
    // No Invoice Screen
    enum  NoInvoices {
        static let noInvoiceTitle = "No Invoices Found"
        static let noInvoiceMessage = "Add your first invoice to stat tracking payments."
        static let noInvoiceActionButton = "Add Invoice"
    }
    
    // Add Invoice Screen
    enum AddInvoice {
        static let clientDetails = "Client Details"
        static let invoiceDetails = "Invoice Details"
        static let clientName = "Client Name"
        static let clientEmail = "Client Email"
        static let invoiceNumber = "Invoice Number"
        static let invoiceDate = "Invoice Due Date"
        static let gracePeriod = "Grace Period in days"
        static let addInvoiceButton = "Add Invoice"
        static let cancelButton = "Cancel"
        static let saveButton = "Save"
        static let successMessage = "Invoice added successfully"
        static let errorMessage = "Failed to add invoice"
        static let successTitle = "Success"
        static let errorTitle = "Error"
        static let defaultCurrency = "USD"
        static let amount = "Amount"
        static let archivedInvoiceMessage = "Invoice Archived"
        static let paidInvoiceMessage = "Invoice marked as paid"
        static let editedInvoiceMessage = "Invoice edited"
        static func addInvoiceCreatedEventMessage(clientName:String,formattedAmount:String)->String{
            return "Invoice created for \(clientName) with amount \(formattedAmount)"

        } 
    }
    
    //Invoice List Screen
    enum InvoiceList {
        static let activeInvoices = "Active Invoices"
        static let archivedInvoices = "Archived Invoices"
        static let archiveInvoiceButton = "Archive Invoice"
        static let markAsPaidButton = "Mark as Paid"
        static let archiveInvoiceIcon = "archivebox"
        static let invoiceMarkedComplete = "Paid"
        static let invoiceArchived = "Stopped pursuing"
        
    }
    // individual row component
    enum RowView {
        static let  archived = "Archived"
        static let daysOverDue = "days overdue"
        static let next = "Next: "
        static let stageCompleted = "Stage: Completed"
        static let stage = "Stage: "
        static let awaitingPayment = "No reminders sent"
        static let friendlyReminder = "Reminder 1 sent"
        static let firmReminder = "Reminder 2 sent"
        static let finalNotice = "Final Notice Sent"
        static let formalDemandLetter = "Formal Demand Issued"
        static let externalAction = "External Action Suggested"
    }
    // filter empty state view component
    enum FilterEmptyState {
        static let all = "No invoices found."
        static let overdue = "No overdue invoices."
        static let paid = "No paid invoices."
        static let createInvoice = "Create an invoice to start tracking payments."
        static let allInvoices = "All invoices are currently on track."
        static let paidInvoices = "Paid invoices will appear here."
        static let docText = "doc.text"
        static let checkmarkShield = "checkmark.shield"
    }
    // invoice detail screen
    enum InvoiceDetail {
        static let startEscalation = "Start Escalation"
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
        
    }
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
        static let allStructuredRemindersSent = "All structured reminders have been sent"
        static let seekProfessionalAssistance = "Seek Professional Assistance"
        static let nextSteps = "Next Steps"
        static let sendFriendlyReminder = "Send Friendly Reminder"
        static let sendFirmReminder = "Send Firm Reminder"
    }
    enum EscalationEvent {
        static let sent = "Sent"
    }
    enum EscalationStage {
        static let awaitingPayment = "Awaiting Payment"
        static let externalAction = "External Action"
        static  let formalDemandLetter = "Formal Demand Letter"
        
    }
}
