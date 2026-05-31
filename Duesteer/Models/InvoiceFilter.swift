//
//  InvoiceFilter.swift
//  PayChaser
//
//  Created by Prashant Bhat on 15/02/26.
//

import Foundation

enum InvoiceFilter: String, CaseIterable, Identifiable {
    case all = "Active"
    case overdue = "Paused"
    case paid = "Completed"

    var id: String {
        rawValue
    }
}
