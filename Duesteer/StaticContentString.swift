//
//  StaticContentString.swift
//  PayChaser
//
//  Created by Prashant Bhat on 07/03/26.
//

import Foundation

enum AnalyticsEvent: String {
    case setupCompleted = "user_onboarded"
    case setUpStarted = "setup_started"
    case onboardingContinueTapped = "onboarding_continue_tapped"
    case setupViewDisplayed = "setup_view_displayed"

    case invoiceListLoaded = "invoice_list_viewed"
    case invoiceDetailsLoaded = "invoice_details_viewed"

    case invoiceCreated = "invoice_created"
    case invoiceMarkedPaid = "invoice_marked_paid"
    case invoiceArchived = "invoice_archived"

    case escalationPreviewed = "escalation_previewed"
    case escalationSent = "escalation_sent"
    case escalationCopied = "escalation_copied"

    case promiseCreated = "promise_created"
    case promiseBroken = "promise_broken"

    case disputeCreated = "dispute_created"
    case disputeResolved = "dispute_resolved"

    case paywallViewed = "paywall_viewed"
    case purchaseStarted = "purchase_started"
    case purchaseCompleted = "purchase_completed"
    case purchaseFailed = "purchase_failed"
    case restorePurchasesTapped = "restore_purchases_tapped"

    case supportTapped = "support_tapped"
    case featureRequest = "feature_request_submitted"
    case bugReport = "bug_report_submitted"
    case pdfExported = "pdf_exported"
    case externalActionViewed = "external_action_viewed"

    case supabaseApiError = "supabase_api_error"
    case overDueInvoiceProtection = "invoice_overdue_invoice_protection"
}

enum AnalyticsScreen: String {
    case setup
    case onboardingContinueTapped = "onboarding_continue_tapped"
    case setupViewDisplayed = "setup_view_displayed"
    case invoiceList = "invoice_list"
    case invoiceDetail = "invoice_detail"
    case addInvoice = "add_invoice"
    case emailPreview = "email_preview"
    case paywall
    case settings
    case externalAction = "external_action"
    case escalationHistory = "escalation_history"
    case overDueInvoiceProtection = "invoice_overdue_invoice_protection"

    var displayName: String {
        switch self {
        case .setup: return "Setup"
        case .onboardingContinueTapped: return "Onboarding Continue Tapped"
        case .setupViewDisplayed: return "Setup View Displayed"
        case .invoiceList: return "Invoice List"
        case .invoiceDetail: return "Invoice Detail"
        case .addInvoice: return "Add Invoice"
        case .emailPreview: return "Email Preview"
        case .paywall: return "Paywall"
        case .settings: return "Settings"
        case .externalAction: return "External Action"
        case .escalationHistory: return "Escalation History"
        case .overDueInvoiceProtection: return "Overdue Invoice Protection"
        }
    }
}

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

    /// external action screen
    enum ExternalAction {
        static let postHogLabelValue = "External Action View"
        static let screenLabelValue = "external_action"
    }

    /// Add Invoice Screen
    enum AddInvoice {
        static let clientDetails = "Client Details"
        static let invoiceDetails = "Invoice Details"
        static let clientName = "Client Name"
        static let organization = "Organization"
        static let organizationPlaceHolderText = "Optional"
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
        static let externalHelpRequired = "Guided escalation completed"
        static let requiredLabel = "Required :"
        static let requiredMessage = "Client name, email, invoice number, and amount."
        static func addInvoiceCreatedEventMessage(
            clientName: String,
            formattedAmount _: String
        ) -> String {
            return "Invoice created for \(clientName)"
        }

        static let invalidClientNameMessage =
            "Enter a valid  name (at least 2 characters)"
        static let invalidInvoiceNumberMessage =
            "Enter a valid invoice number (at least 3 characters)"
        static let invalidAmountMessage =
            "Enter a valid amount greater than 0 and less than 1,000,000"
        static let invalidEmailMessage = "Enter a valid email"
        static let invoiceOverdueNotificationTitle = "Invoice overdue"
        static func invoiceOverdueNotificationBody(
            invoiceNumber: String,
            formattedAmount: String,
            appName: String
        ) -> String {
            """
            Invoice \(invoiceNumber) for \(formattedAmount) is overdue.
            Open \(appName) to start recovery.
            """
        }

        static let fallbackAppName = "PayChaser2"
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
        static let userEmailDefaultsKey = "userEmail"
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
        static func daysOverdue(noOfDays: Int) -> String {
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
        static let unknownReason = "Unknown reason"
        static let paused = "Paused"
        static let pauseIcon = "pause.circle.fill"
        static func afterStage(displayName: String) -> String {
            "after \(displayName)"
        }

        static func pauseReasonParenthetical(text: String) -> String {
            "(\(text))"
        }

        static let awaitingDueDate = "Awaiting due date"
        static let readyToFollowUp = "(Ready to follow up)"
        static let waitingForReply = "(Waiting for reply)"
        static let notYetDueParenthetical = "(Invoice not yet due)"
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
        static let invoiceDetailsTitle = "Invoice Details"
        static let areYouSure = "Are you sure?"
        //        static let invoiceNumber = "Invoice #"
        static let pauseEscalationButtonTitle = "Pause Escalation"
        static let pauseReasonClientRequest = "Client requested time to pay"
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
        static func nextEscalationDueInDays(days: Int) -> String {
            if days <= 0 {
                return "\(nextEscalationDue) today"
            }
            if days == 1 {
                return "\(nextEscalationDue) in 1 day"
            }
            return "\(nextEscalationDue) in \(days) days"
        }

        static let externalRecoveryAfterDeadline =
            "External recovery options available after the deadline"
        static func externalRecoveryTooltip(appName: String) -> String {
            "These are steps outside \(appName), such as professional advice, recovery services, legal support or a formal claim where appropriate."
        }

        static let tooltipInfoImage = "info.circle"
        static func invoiceInfoBannerTitle(nextStageDisplayName: String)
            -> String
        {
            let trimmed = nextStageDisplayName.trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            let displayName = trimmed.isEmpty ? "Next stage" : trimmed
            return "\(displayName) is ready to send"
        }

        static let externalActionTitle = "View External Options"
        static let formalDeadlinePassedBannerTitle =
            "Guided Escalation completed. External recovery options are now available."
        static let formalDeadlinePassedBannerSubTitle =
            "The formal demand deadline has passed and payment has not been marked as received. You can now review external recovery options or close this invoice."
        static let externalActionImage = "arrow.right.circle.fill"
        static let escalationHistoryTitle = "Escalation History"
        static let escalationHistoryImage = "clock.arrow.circlepath"
        static let clientDeclined = "Client declined to pay"
        static let esclateButtonPaperFillImage = "paperplane.fill"
        static let invoiceNotYetDueImage = "clock"
        static let pauseEscalationButtonImage = "pause.circle.fill"
        static let manualResumeTitle = "Resolve"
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
        static let recoveryHistoryTitle = "Client Payment Behaviour"
        static let recoveryHistoryImage = "clock.badge.exclamationmark"
        static let recoveryHistoryDisputesImage = "exclamationmark.bubble.fill"
        static let recoveryHistoryBrokenPromisesImage =
            "calendar.badge.exclamationmark"
        static func recoveryHistoryDisputesLabel(count: Int) -> String {
            count == 1 ? "Dispute" : "Disputes"
        }

        static func recoveryHistoryBrokenPromisesLabel(count: Int) -> String {
            count == 1 ? "Missed commitment" : "Missed commitments"
        }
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

        static let takeExternalActionButton = "Take External Action"
        static let actionSentStatus = "Action Sent"
        static let recommendationSendNow = "Recommendation: Send now"
        static let pendingStatus = "Pending"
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
        static let promiseToPayBroken = "Payment commitment missed"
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
        static let archiveStatus = "Status: Archived"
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
        static let notNowText = "Not now"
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
        static let emailCopiedAlertTitle = "Email copied"
        static let okButton = "OK"
        static let emailNotAvailableMessage =
            "Your email app is not available. We copied the message to your clipboard so you can send it manually."
        static let requestFeatureTitle = "Request a Feature"
        static let requestFeatureIcon = "sparkles"
        static let requestFeatureSubtitle =
            "Tell us what would make DueSteer better"
        static let reportBugTitle = "Report a Bug"
        static let reportBugIcon = "ladybug.fill"
        static let reportBugSubtitle = "Something not working as expected?"
        static let deletingAccountMessage = "Deleting account and data..."
    }

    /// Setup Screen
    enum Setup {
        static let emailAddressPlaceholder = "Email Address"
        static let pleaseWaitMessage = "Please wait..."
        static let agreementPrefix = "By continuing, you agree to our"
        static let agreementConjunction = "and"
        static let termsOfService = "Terms of Service"
        static let privacyPolicy = "Privacy Policy"
    }

    /// Support email templates
    enum SupportEmail {
        static let notAvailable = "Not available"
        static let supportRequestSubject = "DueSteer Support Request"
        static let featureRequestSubject = "DueSteer Feature Request"
        static let bugReportSubject = "DueSteer Bug Report"
        static let keepSubjectNote =
            "Please keep the email subject unchanged. We use the subject line to track and organize support requests. Please do not edit or remove it when sending your email."

        static func supportRequestBody(
            userEmail: String?,
            appVersion: String,
            device: String,
            iosVersion: String
        ) -> String {
            """
            \(keepSubjectNote)

            Hi DueSteer team,

            I need help with:



            ---
            User email: \(userEmail ?? notAvailable)
            App version: \(appVersion)
            Device: \(device)
            iOS version: \(iosVersion)
            """
        }

        static func featureRequestBody(
            userEmail: String?,
            appVersion: String,
            device: String,
            iosVersion: String
        ) -> String {
            """
            \(keepSubjectNote)

            Hi DueSteer team,

            I would like to request this feature:



            Why this would help me:



            ---
            User email: \(userEmail ?? notAvailable)
            App version: \(appVersion)
            Device: \(device)
            iOS version: \(iosVersion)
            """
        }

        static func bugReportBody(
            userEmail: String?,
            appVersion: String,
            device: String,
            iosVersion: String
        ) -> String {
            """
            \(keepSubjectNote)

            Hi DueSteer team,

            I found a bug.

            What happened:



            Steps to reproduce:
            1.
            2.
            3.

            Expected result:



            Actual result:



            ---
            User email: \(userEmail ?? notAvailable)
            App version: \(appVersion)
            Device: \(device)
            iOS version: \(iosVersion)
            """
        }
    }

    /// External Help Screen
    enum ExternalHelp {
        static let title = "Recovery Options"
        static let subtitle =
            "Your guided escalation process is complete. If payment is still outstanding, consider the options below."
        static let contactClientIcon = "phone.fill"
        static let contactClientTitle = "Contact the Client Directly"
        static let contactClientDescription =
            "A direct conversation may help clarify payment plans or outstanding issues."
        static let reviewAgreementIcon = "doc.text.fill"
        static let reviewAgreementTitle = "Gather Supporting Documents"
        static let reviewAgreementDescription =
            "Collect the invoice, agreement, purchase order and relevant communications in case you decide to pursue recovery."
        static let seekAdviceIcon = "person.2.fill"
        static let seekAdviceTitle = "Seek Professional Advice"
        static let seekAdviceDescription =
            "For larger unpaid amounts, consider consulting an accountant, debt recovery specialist or legal professional in your jurisdiction."
        static let dueSteerDisclaimerIcon = "info.circle.fill"
        static let dueSteerDisclaimer = "Important Information"
        static let dueSteerDescription =
            "Duesteer provides a guided escalation process and does not provide legal, accounting or debt recovery advice. Consider local laws, your agreement and appropriate  professional advice before taking further action."
    }

    /// Invoice Metrics component
    enum InvoiceMetrics {
        static let recovered = "Recovered"
        static let pending = "Pending"
        static let lost = "Lost"
    }

    /// Mail flow components
    enum ConfirmEmailSentAction {
        static let title = "Send the email and mark it as sent"
        static let markAsSentButton = "Mark as Sent"
        static let notNowButton = "Not now"
    }

    enum EmailFailureModal {
        static let icon = "exclamationmark.circle.fill"
        static let title = "Email Failed to Send"
        static let message =
            "Something went wrong. Try again or copy the email to send manually."
        static let tryAgainButton = "Try Again "
        static let copyAndSendButton = "Copy Email and Send Manually"
    }

    enum EmailPreview {
        static func invoiceIdText(invoiceNumber: String) -> String {
            "ID: #\(invoiceNumber)"
        }

        static let amountFormat = "Amount: %.2f"
        static func daysOverdueKnown(days: Int) -> String {
            "Status: \(days) days overdue"
        }

        static let daysOverdueUnknown = "Status: unknown days overdue"
        static func sendingTo(email: String) -> String {
            " Sending To:  \(email) "
        }

        static let readyToSendMessage =
            "This email is ready to send. You can edit before sending."
        static let sendViaEmailAppButton = "Send via Email App"
        static let copyEmailButton = "Copy Email"
        static let emailCopiedToast =
            "Email Copied.\n(Includes both subject and body)"
        static let navigationTitle = "Email Preview"
        static let mailNotAvailableAlertTitle = "Email not available"
        static let mailNotAvailableMessage =
            "Mail is not set up on this device. You can copy the email and send it manually."
        static let bulletSeparator = "•"
    }

    enum EmailSavedBanner {
        static let icon = "pencil.and.outline"
        static let title = "Reminder not sent yet."
        static let subtitle = "Continue sending to help recover payment faster."
        static let sendNowButton = "Send Now"
    }

    enum EmailSuccessBanner {
        static let icon = "checkmark.circle.fill"
        static let message = "Reminder sent. Escalation  moved forward."
    }

    enum ReminderInterventionModal {
        static let icon = "exclamationmark.triangle.fill"
        static let title = "Don't lose momentum"
        static func message(invoiceAmount: String) -> String {
            " \(invoiceAmount) is still unpaid. Most clients pay only after follow-ups."
        }

        static let primaryButton = "Send Remider Now"
        static let secondaryButton = "I'll send later"
    }

    /// Archive Confirmation Screen
    enum ArchiveConfirmation {
        static let icon = "archivebox.fill"
        static let archiveAndStopRecovery = "Archive & Stop Recovery"
        static func dueTodayMessage(formattedAmount: String) -> String {
            "Payment of \(formattedAmount) is due today."
        }

        static func overdueByOneDayMessage(formattedAmount: String) -> String {
            "Payment of \(formattedAmount) is overdue by 1 day."
        }

        static func overdueByDaysMessage(formattedAmount: String, days: Int)
            -> String
        {
            "Payment of \(formattedAmount) is overdue by \(days) days."
        }

        static let notePlaceholder = "Add a note (optional)"
        static let cancelButton = "Cancel"
    }

    /// Mark As Paid Confirmation Screen
    enum MarkAsPaidConfirmation {
        static let title = "Mark invoice as paid?"
        static let subtitle = "This stops future reminders for this invoice"
        static let organizationLabel = "Organization"
        static let clientLabel = "Contact"
        static let invoiceLabel = "Invoice"
        static let notProvided = "Not provided"
        static let amountLabel = "Amount"
        static let confirmButton = "Mark as Paid"
        static let cancelButton = "Cancel"
    }

    /// Recommended Action component
    enum RecommendedAction {
        static let title = "Recommended Action"
        static func escalateButton(nextStageDisplayName: String) -> String {
            "Escalate to \(nextStageDisplayName)"
        }

        static let noActionRequired = "No action required at this time."
    }

    /// Status Header component
    enum StatusHeader {
        static func resumesAfter(dateText: String) -> String {
            "Resumes after \(dateText)"
        }

        static func deadline(dateText: String) -> String {
            "Deadline: \(dateText)"
        }

        static func nextFollowUpOn(dateText: String, timeText: String) -> String {
            "Next follow-up on \(dateText) after \(timeText)"
        }

        static func untilDate(dateText: String) -> String {
            " until \(dateText)"
        }
    }

    /// Pause Escalation Screen
    enum PauseEscalation {
        static let question = "What did the client say?"
        static let promisedPaymentIcon = "clock.fill"
        static let promisedPaymentTitle = "Client promised payment"
        static let promisedPaymentSubtitle =
            "They confirmed they will pay on a specific date"
        static let disputedIcon = "exclamationmark.triangle.fill"
        static let disputedTitle = "Invoice disputed"
        static let disputedSubtitle =
            "Client raised a dispute (amount, scope, etc.)"
        static let selectDateLabel = "Select Date"
        static func remindersStopUntilMessage(dateText: String) -> String {
            "Reminders will stop until \(dateText).\n\n You'll be prompted to continue if client hasn't paid"
        }

        static let disputeWarningMessage =
            "Reminders and escalation will be paused. You’ll need to resume escalation manually."
        static func pauseUntilButton(dateText: String) -> String {
            "Pause Until \(dateText)"
        }

        static let pauseEscalationButton = "Pause Escalation"
        static let selectReasonButton = "Select a reason"
        static let sendNextEscalationButton = "Send next escalation"
        static let backToInvoiceDetailsButton = "Back to invoice details"
    }

    /// Followup Preview Screen
    enum FollowupPreview {
        static let title = "Follow-up Preview"
        static let navigationTitle = "Follow-up"
        static let yourName = "Your Name"
        static let namePlaceholder = "Enter your name"
        static let saveButton = "Save"
    }

    /// Analytics / PostHog configuration
    enum Analytics {
        static let postHogProjectToken =
            "phc_urV7cSX7eF8yHuYJhBtLKQBtG2VifRD9SdcCwTYkzTVF"
        static let postHogHost = "https://eu.i.posthog.com"
        static let blockedPropertyKeys: [String] = [
            "client_email",
            "clientEmail",
            "client_name",
            "clientName",
            "invoice_number",
            "invoiceNumber",
            "email_body",
            "emailBody",
            "message_preview",
            "messagePreview",
            "pdf_content",
            "pdfContent",
        ]
        static let emailPropertyKey = "email"
        static let firstSeenPlatformKey = "first_seen_platform"
        static let firstSeenPlatformValue = "ios"
        static let firstIdentifiedAtKey = "first_identified_at"
        static let screenPropertyKey = "screen"
        static let screenNamePropertyKey = "$screen_name"
    }

    /// Shared app-config default values (used as ViewModel initial state and as Supabase fetch fallbacks)
    enum AppConfigDefaults {
        static let recommendedPlan = "yearly"
        static let monthlyPriceDisplay = "$9.99/month"
        static let monthlyPriceAmount = "9.99"
        static let yearlyPriceDisplay = "$59.99/year"
        static let yearlyPriceAmount = "59.99"
        static let yearlyMonthlyEquivalent = "About $5/month, billed yearly"
    }

    /// SupabaseManager — table/column names, config keys, request defaults
    enum Supabase {
        static let projectURLString = "https://qumeqexsmtitkfuplhtn.supabase.co"
        static let publishableKey =
            "sb_publishable_5HpQYAZlfaX7WACiqv18ag_9GXc5xo0"
        static let usersTable = "users"
        static let appConfigTable = "app_config"
        static let emailColumn = "email"
        static let freeQuotaExhaustedColumn = "free_quota_exhausted"
        static let privacyPolicyURLKey = "privacy_policy_url"
        static let termsURLKey = "terms_url"
        static let supportEmailKey = "support_email"
        static let paywallHeadlineKey = "paywall_headline"
        static let paywallSubheadlineKey = "paywall_subheadline"
        static let recommendedPlanKey = "recommended_plan"
        static let yearlyBadgeTextKey = "yearly_badge_text"
        static let monthlyProductIdKey = "monthly_product_id"
        static let yearlyProductIdKey = "yearly_product_id"
        static let freeInvoiceLimitKey = "free_invoice_limit"
        static let freeInvoiceLimitDefault = "2"
        static let monthlyPriceDisplayKey = "monthly_price_display"
        static let monthlyPriceAmountKey = "monthly_price_amount"
        static let yearlyPriceDisplayKey = "yearly_price_display"
        static let yearlyPriceAmountKey = "yearly_price_amount"
        static let yearlyMonthlyEquivalentKey = "yearly_monthly_equivalent"
        static let newClientCoolDownKey = "escalation_cooldown_days_new_client"
        static let paysOnTimeClientCoolDownKey =
            "escalation_cooldown_days_pays_on_time"
        static let paysLateClientCoolDownKey =
            "escalation_cooldown_days_pays_late"
        static let hardToReachClientCoolDownKey =
            "escalation_cooldown_days_hard_to_reach"
        static let formalDemandDeadlineDaysKey = "formal_demand_deadline_days"
        static let formalDemandDeadlineDaysDefault = 7
    }

    /// SubscriptionManager — StoreKit product identifiers
    enum Subscription {
        static let monthlyProductID = "premium_monthly"
        static let yearlyProductID = "premium_yearly"
    }

    /// NotificationManager — debug log messages
    enum NotificationManager {
        static func pendingNotificationsLog(count: Int) -> String {
            "🔔 Pending Notifications: \(count)"
        }

        static func notificationIdentifierLog(identifier: String) -> String {
            "ID: \(identifier)"
        }

        static func notificationTitleLog(title: String) -> String {
            "Title: \(title)"
        }

        static func removedNotificationsLog(count: Int) -> String {
            "Removed \(count) notifications"
        }
    }

    /// UserViewModel — UserDefaults keys
    enum UserViewModel {
        static let senderNameKey = "senderName"
        static let emailKey = "email"
        static let isPremiumKey = "isPremium"
        static let usedWorkflowCountKey = "usedWorkflowCount"
        static let freeQuotaExhaustedKey = "freeQuotaExhausted"
    }

    /// AppReviewManager — UserDefaults keys
    enum AppReview {
        static let lastRequestDateKey = "appReviewLastRequestDate"
        static let lastRequestVersionKey = "appReviewLastRequestVersion"
    }

    /// Archive Category display text (Invoice model)
    enum ArchiveCategory {
        static let wontPay = "Client won’t pay"
        static let notWorthIt = "Not worth pursuing"
        static let manual = "Closed manually"
        static let externalHelpRequired = "Recovery Journey Completed"
        static func archivedDisplayText(categoryDisplayName: String) -> String {
            "Archived • \(categoryDisplayName)"
        }
    }

    /// Invoice model — notification and escalation event text
    enum Invoice {
        static let notificationPermissionDeniedLog =
            "Notification not authorized"
        static func promiseBrokenNotificationTitle(invoiceNumber: String)
            -> String
        {
            "Invoice #\(invoiceNumber) promise broken by client"
        }

        static func promiseBrokenNotificationBody(
            invoiceNumber: String,
            formattedAmount: String
        ) -> String {
            "Invoice #\(invoiceNumber) has a broken payment promise and can be escalated further. Current amount is \(formattedAmount)"
        }

        static func escalationReadyNotificationTitle(invoiceNumber: String)
            -> String
        {
            "Invoice #\(invoiceNumber) is ready for escalation"
        }

        static func escalationReadyNotificationBody(
            invoiceNumber: String,
            formattedAmount: String
        ) -> String {
            "Invoice #\(invoiceNumber) with amount \(formattedAmount) is ready for escalation"
        }

        static func externalActionReadyNotificationTitle(invoiceNumber: String)
            -> String
        {
            "Formal deadline passed for invoice #\(invoiceNumber)"
        }

        static func externalActionReadyNotificationBody(invoiceNumber: String)
            -> String
        {
            "Invoice #\(invoiceNumber) is still not marked as paid. Open DueSteer to choose your next step"
        }

        static func escalationNotificationIdentifier(invoiceID: UUID) -> String {
            "\(invoiceID.uuidString)_escalation"
        }

        static func promiseNotificationIdentifier(invoiceID: UUID) -> String {
            "\(invoiceID.uuidString)_promise"
        }

        static func pausedUntilPromiseMessage(dateText: String) -> String {
            "Invoice paused until \(dateText) due to client's promise to pay"
        }

        static func paymentPromisedMessage(dateText: String) -> String {
            "Payment promised by \(dateText)"
        }

        static let disputeRaisedEventMessage = "Dispute raised"
        static let disputeResolvedEventMessage = "Dispute resolved"
        static func paidOnMessage(dateText: String) -> String {
            "Paid on \(dateText)"
        }
    }

    /// EscalationReportPDFService — PDF export text
    enum EscalationReportPDF {
        static func generatedUsing(appName: String) -> String {
            "Generated using \(appName)"
        }

        static let disclaimer = """
        This report records reminder and escalation activity
        related to this invoice and is provided for record
        keeping purposes only.

        This report does not constitute legal advice.
        """
        static let escalationTimelineTitle = "Escalation timeline"
        static let invoiceDetailsTitle = "Invoice details"
        static let invoiceNumberLabel = "Invoice number"
        static let amountLabel = "Amount"
        static let organizationLabel = "Organization"
        static let clientLabel = "Contact"
        static let reportTitle = "Escalation Report"
        static func generatedOn(dateText: String) -> String {
            "Generated \(dateText)"
        }

        static func referenceNumber(invoiceNumber: String) -> String {
            "Invoice # \(invoiceNumber)"
        }

        static func fileName(invoiceNumber: String, uuid: String) -> String {
            "EscalationReport_\(invoiceNumber)_\(uuid).pdf"
        }
    }

    /// RecoveryEngine service — recommendation reason text
    enum RecoveryEngine {
        static let invoiceMarkedAsPaid = "Invoice marked as paid."
        static let invoiceNotYetOverdue = "Invoice not yet overdue."
        static func escalationAvailable(targetStageDisplayName: String)
            -> String
        {
            "Escalation available. Moving toward \(targetStageDisplayName)."
        }

        static let waitingForCooldown = "Waiting for cooldown."
        static let pausedDueToDispute =
            "Paused: Payment is currently in dispute."
        static let paymentPromiseMissed =
            "Payment promise missed. Ready to resume."
        static let manualResumeFallback = "manual resume"
        static func pausedUntil(dateText: String) -> String {
            "Paused until \(dateText)."
        }

        static let awaitingFormalDemand = "Awaiting sending of formal demand."
        static let legalDeadlinePassed =
            "Legal deadline passed. Ready for external action."
        static let waitingForLegalDeadline = "Waiting for 7-day legal deadline."
    }

    /// UserSettings model
    enum UserSettings {
        static let defaultID = "primary"
        static func fetchErrorMessage(error: Error) -> String {
            "Failed to fetch user settings: \(error.localizedDescription)"
        }

        static func saveErrorMessage(error: Error) -> String {
            "Failed to save user settings: \(error.localizedDescription)"
        }
    }
}

