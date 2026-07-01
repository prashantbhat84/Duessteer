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
    var recommendedPlan: String = "yearly"
    var yearlyBadgeText: String = ""

    var monthlyProductId: String = ""
    var yearlyProductId: String = ""
    var freeInvoiceLimit: Int = 1
    var monthlyPriceDisplay: String = "$9.99/month"
    var monthlyPriceAmount: String = "9.99"
    var yearlyPriceDisplay: String = "$59.99/year"
    var yearlyPriceAmount: String = "59.99"
    var yearlyMonthlyEquivalent: String = "About $5/month, billed yearly"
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
