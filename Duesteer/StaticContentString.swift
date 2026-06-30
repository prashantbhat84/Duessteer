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
    static let postHogScreenLabel = "$screen"
    static let filter = "Filter"
    static let unknown = "Unknown"
    static let invoiceNumber = "Invoice #"
    static let currency = "currency"
   static let postHogInvoiceNumber = "invoice_number"
    static let freeInvoiceCount = "free_invoice_count"

    /// No Invoice Screen
    enum NoInvoices {
        static let noInvoiceTitle = "No Invoices Found"
        static let noInvoiceMessage =
            "Add your first invoice to stat tracking payments."
        static let noInvoiceActionButton = "Add Invoice"
        static let noInvoiceImage = "doc.text"
    }
    // external action screen
    enum ExternalAction{
        static let postHogLabelValue = "External Action View"
        static let screenLabelValue = "external_action"
        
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
        static let postHogLabelValue = "Add Invoice View"
        static let screenLabelValue = "add_invoice"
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
        static let settingsImage = "gearshape"
        static let addInvoiceImage = "plus.circle.fill"
        static let subscriptionStatusErrorMessage =
            "Failed to refresh subscription status"
        static let emailLabel = "email"
        static let screenLabel = "screen"
        static let screenLabelValue = "invoice_list"
        static let postHogLabelValue = "Invoice list view"
        static let deletedMessage = "Deleted from list view"
        static let errorDeletingMessage = "Error deleting invoice"
        static let errorMarkingAsPaidMessage =
            "Error in setting invoice status to paid"

    }

    /// individual row component
    enum RowView {
        static let archived = "Archived"
        static let daysOverDue = "days overdue"
        static let dayOverDue = "day overdue"
        static func daysOverdue(noOfDays: Int)-> String{
            if noOfDays == 1 {
                return "\(noOfDays) day overdue"
            }
            return "\(noOfDays) days overdue"
        }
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
        //        static let invoiceNumber = "Invoice #"
        static let pauseEscalationButtonTitle = "Pause Escalation"
        static let pauseReasonClientRequest = "Client requested  time to pay"
        static let pauseReasonDispute = "Invoice is under dispute"
        static let pauseReasonManual = "Manual"
        static let pauseReasonInternalHold = "Internal hold on invoice"
        static let pauseReasonClientRequestShortLabel = "Payment extension"
        static let pauseReasonDisputeShortLabel = "Dispute"
        static let pauseReasonManualShortLabel = "Paused"
        static let pauseReasonInternalHoldShortLabel = "Internal hold"
        static let startEscalationTitle = "Start Escalation"
        static let pausedBannerTitle = "Escalation paused due to dispute"
        static let pausedBannerSubTitle =
            "No reminders will be sent until you resume."
        static let nextEscalationDue = "Next follow-up due"
        static func invoiceInfoBannerTitle(nextStageDisplayName: String)
            -> String
        {
            let trimmed = nextStageDisplayName.trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            let displayName = trimmed.isEmpty ? "Next stage" : trimmed
            return "\(displayName) is ready to send"
        }
        static let externalActionTitle = "Proceed to External Action"
        static let externalActionImage = "arrow.right.circle.fill"
        static let escalationHistoryTitle = "Escalation History"
        static let escalationHistoryImage = "clock.arrow.circlepath"
        static let clientDeclined = "Client declined to pay"
        static let esclateButtonPaperFillImage = "paperplane.fill"
        static let invoiceNotYetDueImage = "clock"
        static let pauseEscalationButtonImage = "pause.circle.fill"
        static let manualResumeTitle = "Resolve Dispute"
        static let manualResumeImage = "play.fill"
        static let customerReplyDialogImage = "questionmark.bubble.fill"
        static let checkClientResponseTitle = "Check Client Response"
        static let clientResponseQuestion =
            "Has the client replied? If so, you should pause to review their response."
        static let clientResponseNotReceived = "No reply, continue escalation"
        static let clientResponseReceived = "Yes, review response"
        static let notNow = "Not now"
        static let invoiceInfoBannerImage = "info.bubble.fill"
        static let screenLabelValue = "invoice_detail"
        static let postHogLabelValue = "Invoice Detail view"
    }
    enum ResolveDisputeModal {
        static let clientPaid = "Client paid"
        static let clientPromisedPayment = "Client promised payment"
        static let clientDeclined = "Client declined"
        static let clientPaidSubtitle = "Payment has been received"
        static let clientPromisedPaymentSubtitle =
            "They will pay on a specific date"
        static let clientDeclinedSubtitle = "Client refused to pay"
        static let disputeResolutionQuestion =
            "What was the outcome of the dispute?"
        static let receivedDate = "Date Received"
        static let expectedDate = "Expected Date"
        static let selectedOptionImage = "calendar"
        static let infoCircleImage = "info.circle.fill"
        static let infoTextPaid =
            "Reminders and escalation will stop permanently. The invoice will be marked as settled."
        static let infoTextPaused =
            "Reminders will pause until the selected date. Escalation resumes if still unpaid."
        static let infoTextDeclined =
            "Invoice will be archived and recovery will stop. This cannot be undone."
        static let setFollowUp = "Set Follow-up Date"
        static let selectedDateLessText =
            "Follow-up date must be today or in the future."
        static let selectedDateMoreText =
            "Payment date cannot be in the future."
        static let isSelectedTrue = "checkmark.circle.fill"
        static let isSelectedFalse = "circle"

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
        static let paymentDueToday = "Payment due today"
        static let paymentDueTomm = "Payment due tommorow"
        static let notDueInvoice = "Invoice is not yet due"
        static func dueMessage(indicator: Bool, value: String) -> String {
            if indicator {
                return "Payment due  in \(value) days"
            } else {
                return "Payment due on \(value)"
            }
        }
    }

    enum EscalationEvent {
        static let sent = "Sent"
        static let escalation = "Escalation"
        static let edited = "Edited"
        static let paused = "Paused"
        static let resumed = "Resumed"
        static let created = "Created"
        static let completed = "Completed"
        static let invoiceMarkedAsPaid = "Marked as Paid"
        static let invoiceArchived = "Invoice Archived"
        static let invoiceCreated = "Invoice Created"
        static let invoiceEdited = "Invoice Edited"
        static let invoiceEscalationPaused = "Escalation Paused"
        static let invoiceEscalationResumed = "Escalation Resumed"
        static let promiseToPay = "Promise to Pay"
        static let disputeRaised = "Dispute Raised"
        static let disputeResolved = "Dispute Resolved"
        static let promiseToPayMade = "Promise to Pay Made"
    }

    enum EscalationStage {
        static let awaitingPayment = "Awaiting Payment"
        static let externalAction = "External Action"
        static let formalDemandLetter = "Formal Demand Letter"
        static let paid = "Paid"
        static let paused = "Invoice escalation paused"
    }
    enum EscalationHistory {
        static let preparingShareText = "Preparing share options..."
        static let exportEscalationReportTitle = "Export Escalation Report"
        static let noRecoveryActivityTitle = "No recovery activity yet"
        static let noEscaltionActivityImage = "info.circle"
        static let noEscaltionActivityText =
            "Reports become available after the first recovery action."
        static let paidStatus = "Status: Paid"
        static func getInvoiceNumber(invoiceNumber: String) -> String {
            "Invoice \(invoiceNumber)"
        }
        static func getDetails(key: Int, value: String) -> String {
            switch key {
            case 1:
                return "Invoice \(value)"
            case 2:
                return "Client \(value)"
            case 3:
                return "Last activity: \(value)"
            default:
                return ""
            }
        }
        static func notYetDue(displayName: String?) -> String {
            return "Current Stage: \(displayName ?? "Not yet due")"
        }
        static let postHogLabelValue = "Escalation History View"
        static let screenLabelValue = "escalation_history"
    }
    enum paywall {
        static let monthlyPremium = "premium_monthly"
        static let yearlyPremium = "premium_yearly"
        static let paywallCrownImage = "crown.fill"
        static let mainText =
            "One overdue invoice can make the yearly plan pay for itself."
        static let secondaryText =
            "Keep using guided follow-ups, escalating pressure, and PDF history across every overdue invoice."
        static let unlimitedInvoiceText = "Guided follow-ups when clients delay"
        static let unlimitedWorkFlows = "Step-by-step pressure escalation"
        static let professionalEmails = "PDF history for every overdue invoice"
        static let monthly = "MONTHLY"
        static let yearly = "YEARLY"
        static let perMonth = "/month"
        static let perYear = "/year"
        static let activatePremiumText = "Activating Premium ..."
        static let startPremium = "Start Yearly Plan"
        static let startMonthlyPremium = "Start Monthly Plan"
        static let restorePurchase = "Restore Purchases"
        static let freePlanText = "Continue with Free Plan"
        static let terms =
            "By subscribing you agree to our Terms & Conditions and Privacy Policy."
        static let featureImage = "checkmark.circle.fill"
        static let postHogLabelValue = "PayWall View"
        static let screenLabelValue = "paywall_viewed"
    }
    enum settings {
        static let infoDictionary = "CFBundleShortVersionString"
        static let screenTitle = "Settings"
        static let deleteAccount = "Delete Account & Data"
        static let deleteButton = "Delete"
        static let deleteMessage = """
            This will permanently remove all invoices, payment tracking history, reminders and PayChaser data.

            This action cannot be undone.
            """
        static let account = "ACCOUNT"
        static let emailIconImage = "envelope.fill"
        static let emailAddress = "Email Address"
        static let emailAddressInfo = "Email cannot be changed"
        static let subscriptionTitle = "SUBSCRIPTION"
        static let currentPlan = "Current Plan"
        static let premium = "Premium"
        static let free = "Free"
        static let supportTitle = "SUPPORT"
        static let supportIconImage = "message.fill"
        static let contactSupport = "Contact Support"
        static let legal = "LEGAL"
        static let legalImage = "shield.fill"
        static let privacyPolicy = "Privacy Policy"
        static let termsImage = "doc.text.fill"
        static let termsOfService = "Terms of Service"
        static let aboutTitle = "ABOUT"
        static let appVersion = "App Version"
        static let dangerZoneTitle = "DANGER ZONE"
        static let premiumUpgradeText = "Upgrade to Premium"
        static let recoverUnlimitedInvoicesText = "Recover unlimited invoices"
        static let advancedPaymentRecoveryText =
            "Advanced payment recovery tools"
        static let viewPlansText = "View Plans →"
        static let premiumContentImage = "checkmark.seal.fill"
        static let activePremiumText = "Premium Active"
        static let settingsRowImage = "chevron.right"
        static let build = "CFBundleVersion"
        static let version = "CFBundleShortVersionString"
        

    }

}
