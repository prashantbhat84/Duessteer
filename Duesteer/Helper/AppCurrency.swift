//
//  AppCurrency.swift
//  Duesteer
//
//  Centralized currency helpers. The app's default currency follows the user's
//  region, while formatting is always done against the currency an invoice was
//  created with, so amounts render correctly per chosen currency.
//

import Foundation

enum AppCurrency {
    /// The default currency for the user's region. Used when a new invoice is
    /// created and for app-level (non per-invoice) formatting.
    static var code: String {
         Locale.current.currency?.identifier ?? "USD"
       
    }

    /// Currency symbol for the user's region.
    static var symbol: String {
        symbol(for: code)
    }

    /// Currency symbol for a specific currency code, for the current locale.
    static func symbol(for currencyCode: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyCode
        return formatter.currencySymbol ?? currencyCode
    }

    /// Formats an amount against the given currency code (defaults to the
    /// region currency), using localized number formatting.
    static func format(_ amount: Double, code currencyCode: String = AppCurrency.code) -> String {
        amount.formatted(.currency(code: currencyCode).locale(.current))
    }
}
