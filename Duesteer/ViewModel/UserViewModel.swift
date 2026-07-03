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

    init() {
        self.senderName =
            UserDefaults.standard.string(forKey: StaticContent.UserViewModel.senderNameKey) ?? ""
        self.email = UserDefaults.standard.string(forKey: StaticContent.UserViewModel.emailKey) ?? ""
        self.isPremium = UserDefaults.standard.bool(forKey: StaticContent.UserViewModel.isPremiumKey)
        self.usedWorkflowCount = UserDefaults.standard.integer(forKey: StaticContent.UserViewModel.usedWorkflowCountKey)

    }
    @MainActor
    func clearLocalUser() {
        senderName = ""
        email = ""
        isPremium = false
        usedWorkflowCount = 0

        UserDefaults.standard.removeObject(forKey: StaticContent.UserViewModel.senderNameKey)
        UserDefaults.standard.removeObject(forKey: StaticContent.UserViewModel.emailKey)
        UserDefaults.standard.removeObject(forKey: StaticContent.UserViewModel.isPremiumKey)
        UserDefaults.standard.removeObject(forKey: StaticContent.UserViewModel.usedWorkflowCountKey)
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
    func refreshSubscriptionStatus()async throws {

         let status = try await SupabaseManager.shared.refreshSubscriptionStatus(email: self.email)
         self.updatePremium(status)
    }
    func increaseUsedWorkflowCount(){
        usedWorkflowCount += 1
        UserDefaults.standard.set(usedWorkflowCount, forKey: StaticContent.UserViewModel.usedWorkflowCountKey)
    }
}
