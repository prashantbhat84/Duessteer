//
//  TemplateSelector.swift
//  PayChaser
//
//  Created by Prashant Bhat on 28/03/26.
//

enum TemplateKey: String, CaseIterable, Codable {
    
    // MARK: - Friendly
    case friendly_low
    case friendly_medium
    case friendly_high
    
    // MARK: - Firm
    case firm_low
    case firm_medium
    case firm_high
    
    // MARK: - Final Notice
    case final_low
    case final_medium
    case final_high
    
    // MARK: - Formal Demand
    case demand_low
    case demand_medium
    case demand_high
}

 func templateKeyFor(
    stage: EscalationStage,
    urgency: RecoveryState.UrgencyLevel
) -> TemplateKey? {
    
    switch (stage, urgency) {
        
    case (.friendlyReminder, .low):
        return .friendly_low
        
    case (.friendlyReminder, .medium):
        return .friendly_medium
        
    case (.friendlyReminder, .high):
        return .friendly_high
        
    case (.firmReminder, .low):
        return .firm_low
        
    case (.firmReminder, .medium):
        return .firm_medium
        
    case (.firmReminder, .high):
        return .firm_high
        
    case (.finalNotice, .low):
        return .final_low
        
    case (.finalNotice, .medium):
        return .final_medium
        
    case (.finalNotice, .high):
        return .final_high
        
    case (.formalDemandLetter, .low):
        return .demand_low
        
    case (.formalDemandLetter, .medium):
        return .demand_medium
        
    case (.formalDemandLetter, .high):
        return .demand_high
    case (.awaitingPayment, _),
        (.externalAction, _),
        (.paid, _):
            return nil
        
    case (.formalDemandLetter, .none):
         return nil
    case (.finalNotice, .none):
         return nil
    case (.firmReminder, .none):
         return nil
    case (.friendlyReminder, .none):
        return nil
    @unknown default:
        return nil // safe fallback
    }
}
struct EmailTemplate {
    let subject: String
    let body: String

}

struct TemplateStore {
    
    static func template(for key: TemplateKey) -> EmailTemplate {
        switch key {
            
        case .friendly_low:
            return EmailTemplate(
                subject: StaticContent.emailTemplateStore.getFriendlyLowReminderSubject(invoiceNumber: "{invoice_number}"),
                body: """
                    
                    """
            )
        case .friendly_medium:
            return EmailTemplate(
                subject: StaticContent.emailTemplateStore.getFriendlyMediumReminderSubject(invoiceNumber: "{invoice_number}"),
                body: "..."
            )
        case .friendly_high:
            return EmailTemplate(
                subject: StaticContent.emailTemplateStore.getFriendlyHighReminderSubject(invoiceNumber: "{invoice_number}"),
                body: "..."
            )
        case .firm_low:
            return EmailTemplate(
                subject: StaticContent.emailTemplateStore.getFirmLowRemiderSubject(invoiceNumber: "{invoice_number}"),
                body: "..."
            )
        case .firm_medium:
            return EmailTemplate(
                subject: StaticContent.emailTemplateStore.getFirmMediumReminderSubject(invoiceNumber: "{invoice_number}"),
                body: "..."
            )
        case .firm_high:
            return EmailTemplate(
                subject: StaticContent.emailTemplateStore.getFirmHighReminderSubject(invoiceNumber: "{invoice_number}"),
                body: "..."
            )
        case .final_low:
            return EmailTemplate(
                subject: StaticContent.emailTemplateStore.getFinalNoticeLowSubject(invoiceNumber: "{invoice_number}"),
                body: "..."
            )
        case .final_medium:
            return EmailTemplate(
                subject: StaticContent.emailTemplateStore.getFinalNoticeMediumSubject(invoiceNumber: "{invoice_number}"),
                body: "..."
            )
            
        case .final_high:
            return EmailTemplate(
                subject: StaticContent.emailTemplateStore.getFinalNoticeHighSubject(invoiceNumber: "{invoice_number}"),
                body: "..."
            )
        case .demand_low:
            return EmailTemplate(
                subject: StaticContent.emailTemplateStore.getFormalDemandLowSubject(invoiceNumber: "{invoice_number}"),
                body: "..."
            )
        case .demand_medium:
            return EmailTemplate(
                subject: StaticContent.emailTemplateStore.getFormalDemandMediumSubject(invoiceNumber: "{invoice_number}"),
                body: "..."
            )
        case .demand_high:
            return EmailTemplate(
                subject: StaticContent.emailTemplateStore.getFormalDemandHighSubject(invoiceNumber: "{invoice_number}"),
                body: "..."
            )
          
        }
    }
}

