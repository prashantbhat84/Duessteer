//
//  Invoice.swift
//  PayChaser
//
//  Created by Prashant Bhat on 12/02/26.
//
import Foundation
import SwiftData

@Model
final class Invoice {

    var id: UUID
    var clientName: String
    var amount: Double
    var currency: String
    var dueDate: Date
    var createdAt: Date
    var isPaid: Bool
    var notes: String?
    var  isOverDue: Bool {
        !isPaid && dueDate < Date()
    }

    init(
        clientName: String,
        amount: Double,
        currency: String,
        dueDate: Date,
        isPaid: Bool = false,
        notes: String? = nil
    ) {
        self.id = UUID()
        self.clientName = clientName
        self.amount = amount
        self.currency = currency
        self.dueDate = dueDate
        self.createdAt = Date()
        self.isPaid = isPaid
        self.notes = notes
    }
}

