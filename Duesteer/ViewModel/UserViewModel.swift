//
//  UserViewModel.swift
//  Duesteer
//
//  Created by Prashant Bhat on 13/06/26.
//

import Foundation
import Observation

@Observable
final class UserViewModel {
    //    static let shared = UserViewModel()
    var senderName: String
    var email: String
    var isPremium: Bool
    var usedWorkflowCount: Int
    var freeQuotaExhausted: Bool

    init() {
        senderName =
            UserDefaults.standard.string(forKey: StaticContent.UserViewModel.senderNameKey) ?? ""
        email = UserDefaults.standard.string(forKey: StaticContent.UserViewModel.emailKey) ?? ""
        isPremium = UserDefaults.standard.bool(forKey: StaticContent.UserViewModel.isPremiumKey)
        usedWorkflowCount = UserDefaults.standard.integer(forKey: StaticContent.UserViewModel.usedWorkflowCountKey)
        freeQuotaExhausted = UserDefaults.standard.bool(forKey: StaticContent.UserViewModel.freeQuotaExhaustedKey)
    }

    @MainActor
    func clearLocalUser() {
        senderName = ""
        email = ""
        isPremium = false
        usedWorkflowCount = 0
        freeQuotaExhausted = false

        UserDefaults.standard.removeObject(forKey: StaticContent.UserViewModel.senderNameKey)
        UserDefaults.standard.removeObject(forKey: StaticContent.UserViewModel.emailKey)
        UserDefaults.standard.removeObject(forKey: StaticContent.UserViewModel.isPremiumKey)
        UserDefaults.standard.removeObject(forKey: StaticContent.UserViewModel.usedWorkflowCountKey)
        UserDefaults.standard.removeObject(forKey: StaticContent.UserViewModel.freeQuotaExhaustedKey)
    }

    func updateName(_ name: String) {
        senderName = name
        UserDefaults.standard.set(name, forKey: StaticContent.UserViewModel.senderNameKey)
    }

    func updateEmail(_ email: String) {
        self.email = email
        UserDefaults.standard.set(email, forKey: StaticContent.UserViewModel.emailKey)
        AnalyticsManager.shared.identifyUser(email: email)
    }

    func updatePremium(_ premium: Bool) {
        isPremium = premium
        UserDefaults.standard.set(premium, forKey: StaticContent.UserViewModel.isPremiumKey)
    }

    func updateFreeQuotaExhausted(_ exhausted: Bool) {
        freeQuotaExhausted = exhausted
        UserDefaults.standard.set(exhausted, forKey: StaticContent.UserViewModel.freeQuotaExhaustedKey)
    }

    /// Persists the flag to Supabase, then mirrors it locally so both stay in sync.
    func setFreeQuotaExhausted(_ exhausted: Bool) async throws {
        updateFreeQuotaExhausted(exhausted)
        try await SupabaseManager.shared.updateFreeQuotaExhausted(
            email: email
//            value: exhausted
        )
    }

    func refreshSubscriptionStatus() async throws {
        let status = try await SupabaseManager.shared.refreshSubscriptionStatus(email: email)
        updatePremium(status)
    }

    func refreshFreeQuotaExhausted() async throws {
        let remoteValue = try await SupabaseManager.shared
            .fetchFreeQuotaExhausted(email: email)

        let effectiveValue = freeQuotaExhausted || remoteValue
        updateFreeQuotaExhausted(effectiveValue)

        if effectiveValue, !remoteValue {
            try await SupabaseManager.shared.updateFreeQuotaExhausted(
                email: email,
//                value: true
            )
        }
    }

    func increaseUsedWorkflowCount(freeWorkFlowLimit: Int) {
        guard !freeQuotaExhausted else {
            return
        }
        usedWorkflowCount += 1
        UserDefaults.standard.set(usedWorkflowCount, forKey: StaticContent.UserViewModel.usedWorkflowCountKey)
        guard usedWorkflowCount >=  freeWorkFlowLimit else {
               return
           }

        Task{
            do{
                try await setFreeQuotaExhausted(true)
            }catch{
                AnalyticsManager.shared.logError(
                               error.localizedDescription,
                               screen: .addInvoice,
                               attributes: [
                                   StaticContent.InvoiceList.emailLabel: email
                               ]
                           )
            }
        }
    }
}
