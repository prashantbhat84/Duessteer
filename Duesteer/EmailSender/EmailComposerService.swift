//
//  EmailComposerService.swift
//  PayChaser
//
//  Created by Prashant Bhat on 08/05/26.
//

// EmailComposerService.swift
import Foundation
import SwiftData

final class EmailComposerService {
    

    static func createDraft(
        invoice: Invoice,
        recoveryState: RecoveryState?,
        overrideStage: EscalationStage? = nil,
        overrideUrgency: RecoveryState.UrgencyLevel? = nil
    ) -> EmailDraft? {
     

        guard let recoveryState else { return nil }
//        let settings = UserSettingsStore.shared.getOrCreate(
//                   context: context
//        let settings = UserViewModel.shared.senderName
               
        let trimmedSender = (
            UserDefaults.standard.string(forKey: "senderName") ?? ""
        )
        .trimmingCharacters(in: .whitespacesAndNewlines)

        
      

        let effectiveState = RecoveryState(
            id: UUID(),
            currentStage: recoveryState.currentStage,
            nextRecommendedStage: overrideStage ?? recoveryState.nextRecommendedStage,
            daysOverdue: recoveryState.daysOverdue,
            urgency: overrideUrgency ?? recoveryState.urgency,
            recommendationReason: recoveryState.recommendationReason,
            canEscalate: recoveryState.canEscalate,
            escalationExhausted: recoveryState.escalationExhausted,
            externalActionAvailable: recoveryState.externalActionAvailable,
            nextAvailableDate: recoveryState.nextAvailableDate,
            status: recoveryState.status
        )
        print(effectiveState)
        print("===== EMAIL STATE DEBUG =====")
        print("invoiceNumber:", invoice.invoiceNumber)
        print("clientType:", invoice.clientType.rawValue)
        print("dueDate:", invoice.dueDate)
        print("gracePeriod:", invoice.gracePeriod)
        print("currentStage:", effectiveState.currentStage)
        print("nextRecommendedStage:", effectiveState.nextRecommendedStage as Any)
        print("daysOverdue:",effectiveState.daysOverdue)
        print("urgency:", effectiveState.urgency)
        print("status:", effectiveState.status)
        print("=============================")

        guard let email = Duesteer.buildEmail(
            state: effectiveState,
            invoice: invoice,
            senderName: trimmedSender
        ) else{
            return nil
        }

        return EmailDraft(
            recipient: invoice.clientEmail,
            subject: email.subject,
            body: email.body
        )
    }
}
