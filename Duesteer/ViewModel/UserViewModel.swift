//
//  UserViewModel.swift
//  Duesteer
//
//  Created by Prashant Bhat on 13/06/26.
//

import Observation
import Foundation

@Observable
final class UserViewModel {
//    static let shared = UserViewModel()
    var senderName: String
    var email: String
    var isPremium: Bool

      init() {
        self.senderName = UserDefaults.standard.string(forKey: "senderName") ?? ""
        self.email = UserDefaults.standard.string(forKey: "email") ?? ""
        self.isPremium = UserDefaults.standard.bool(forKey: "isPremium")
        
    }

    func updateName(_ name: String) {
        senderName = name
        UserDefaults.standard.set(name, forKey: "senderName")
    }

    func updateEmail(_ email: String) {
        self.email = email
        UserDefaults.standard.set(email, forKey: "email")
    }

    func updatePremium(_ premium: Bool) {
        isPremium = premium
        UserDefaults.standard.set(premium, forKey: "isPremium")
    }
}
