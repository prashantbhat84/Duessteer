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

    var newClientCoolDown: Int = 0
    var paysOnTimeClientCoolDown: Int = 0
    var paysLateClientCoolDown: Int = 0
    var hardToReachClientCoolDown: Int = 0
    var formalDemandDeadlineDays: Int = 0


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

        newClientCoolDown = config.newClientCoolDown
        paysOnTimeClientCoolDown = config.paysOnTimeClientCoolDown
        paysLateClientCoolDown = config.paysLateClientCoolDown
        hardToReachClientCoolDown = config.hardToReachClientCoolDown
        formalDemandDeadlineDays = config.formalDemandDeadlineDays

        applyEscalationCooldowns()
    }

    /// Pushes the fetched cool-down values into the runtime store the
    /// escalation engine reads from. Non-positive values (missing/misconfigured
    /// remote keys default to 0) are ignored so the seeded defaults survive.
    private func applyEscalationCooldowns() {
        let store = EscalationConfigStore.shared
        if newClientCoolDown > 0 { store.newClientCoolDown = newClientCoolDown }
        if paysOnTimeClientCoolDown > 0 { store.paysOnTimeClientCoolDown = paysOnTimeClientCoolDown }
        if paysLateClientCoolDown > 0 { store.paysLateClientCoolDown = paysLateClientCoolDown }
        if hardToReachClientCoolDown > 0 { store.hardToReachClientCoolDown = hardToReachClientCoolDown }
        if formalDemandDeadlineDays > 0 { store.formalDemandDeadlineDays = formalDemandDeadlineDays }
    }
    func setAppName() {
        let appName =
        Bundle.main.object(
            forInfoDictionaryKey: "CFBundleDisplayName"
        ) as? String ?? StaticContent.AddInvoice.fallbackAppName
        self.appName = appName
        
    }
}
