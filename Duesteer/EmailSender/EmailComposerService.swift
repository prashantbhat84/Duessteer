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
        context: ModelContext,
        overrideStage: EscalationStage? = nil,
        overrideUrgency: RecoveryState.UrgencyLevel? = nil
    ) -> EmailDraft? {
     

        guard let recoveryState else { return nil }
        let settings = UserSettingsStore.shared.getOrCreate(
                   context: context
               )
        let trimmedSender = settings?.senderName.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                let senderName = trimmedSender.isEmpty ? "DueSteer" : trimmedSender
//        let senderName = settings?.senderName
//                   .trimmingCharacters(
//                       in: .whitespacesAndNewlines
//                   )
//                   .isEmpty
//                   ? "DueSteer"
//        : settings?.senderName
        
      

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

        guard let email = Duesteer.buildEmail(
            state: effectiveState,
            invoice: invoice,
            senderName: senderName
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
