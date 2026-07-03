//
//  AppConfigViewModel.swift
//  Duesteer
//
//  Created by Prashant Bhat on 14/06/26.
//

import Observation
import Foundation

@MainActor
@Observable
final class AppConfigViewModel {

    var privacyPolicyURL: String = ""
    var termsURL: String = ""
    var supportEmail: String = ""
    var paywallHeadline: String = ""
    var paywallSubheadline: String = ""
    var recommendedPlan: String = StaticContent.AppConfigDefaults.recommendedPlan
    var yearlyBadgeText: String = ""

    var monthlyProductId: String = ""
    var yearlyProductId: String = ""
    var freeInvoiceLimit: Int = 1
    var monthlyPriceDisplay: String = StaticContent.AppConfigDefaults.monthlyPriceDisplay
    var monthlyPriceAmount: String = StaticContent.AppConfigDefaults.monthlyPriceAmount
    var yearlyPriceDisplay: String = StaticContent.AppConfigDefaults.yearlyPriceDisplay
    var yearlyPriceAmount: String = StaticContent.AppConfigDefaults.yearlyPriceAmount
    var yearlyMonthlyEquivalent: String = StaticContent.AppConfigDefaults.yearlyMonthlyEquivalent
    var appName : String = ""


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
        freeInvoiceLimit =  Int(config.freeInvoiceLimit) ?? 1
        monthlyPriceDisplay = config.monthlyPriceDisplay
        monthlyPriceAmount = config.monthlyPriceAmount
        yearlyPriceDisplay = config.yearlyPriceDisplay
        yearlyPriceAmount = config.yearlyPriceAmount
        yearlyMonthlyEquivalent = config.yearlyMonthlyEquivalent
        
    }
    func setAppName() {
        let appName =
        Bundle.main.object(
            forInfoDictionaryKey: "CFBundleDisplayName"
        ) as? String ?? StaticContent.AddInvoice.fallbackAppName
        self.appName = appName
        
    }
}
