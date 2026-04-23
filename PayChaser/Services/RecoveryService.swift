//
//  RecoveryService.swift
//  PayChaser
//
//  Created by Prashant Bhat on 19/04/26.
//

struct RecoveryService {

    private let engine = RecoveryEngine()

    func evaluate(_ invoice: Invoice) -> RecoveryState {
        engine.evaluate(invoice: invoice)
    }

    func dueInvoices(from invoices: [Invoice]) -> [RecoveryState] {
        invoices
            .map { engine.evaluate(invoice: $0) }
            .filter { $0.isDueForAction }
    }
}
