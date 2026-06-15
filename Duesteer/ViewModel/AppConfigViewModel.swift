//
//  AppConfigViewModel.swift
//  Duesteer
//
//  Created by Prashant Bhat on 14/06/26.
//

import Observation

@MainActor
@Observable
final class AppConfigViewModel {

    var privacyPolicyURL: String = ""
    var termsURL: String = ""
    var supportEmail: String = ""
    var paywallHeadline: String = ""
    var paywallSubheadline: String = ""
    var recommendedPlan: String = "yearly"
    var yearlyBadgeText: String = ""

    var monthlyProductId: String = ""
    var yearlyProductId: String = ""

//    func load(_ privacyURL: String, _ terms: String, _ supportEmail: String) {
//        self.privacyPolicyURL = privacyURL
//        self.termsURL = terms
//        self.supportEmail = supportEmail
//        
//    }
    func load(config: AppConfig) {
        privacyPolicyURL = config.privacyPolicyURL
        termsURL = config.termsURL
        supportEmail = config.supportEmail

        paywallHeadline = config.paywallHeadline
        paywallSubheadline = config.paywallSubheadline
        recommendedPlan = config.recommendedPlan
        yearlyBadgeText = config.yearlyBadgeText

        monthlyProductId = config.monthlyProductId
        yearlyProductId = config.yearlyProductId
    }
}
