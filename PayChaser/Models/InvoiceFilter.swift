//
//  InvoiceFilter.swift
//  PayChaser
//
//  Created by Prashant Bhat on 15/02/26.
//

import Foundation

enum InvoiceFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case overdue = "Overdue"
    case paid = "Paid"

    var id: String {
        rawValue
    }
}
