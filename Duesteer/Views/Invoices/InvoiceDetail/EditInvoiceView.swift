//
//  EditInvoiceView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 19/02/26.
//
import SwiftData
import SwiftUI

struct EditInvoiceView: View {
    @Bindable var invoice: Invoice

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    // Local editable copies (so we don’t mutate live until Save)
    @State private var clientName: String
    @State private var clientEmail: String
    @State private var invoiceNumber: String
    @State private var amount: Double
    @State private var dueDate: Date

    init(invoice: Invoice) {
        self.invoice = invoice

        _clientName = State(initialValue: invoice.clientName)
        _clientEmail = State(initialValue: invoice.clientEmail)
        _invoiceNumber = State(initialValue: invoice.invoiceNumber)
        _amount = State(initialValue: invoice.amount)
        _dueDate = State(initialValue: invoice.dueDate)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(StaticContent.EditInvoice.client) {
                    TextField(
                        StaticContent.AddInvoice.clientName,
                        text: $clientName
                    )
                    TextField(
                        StaticContent.AddInvoice.clientEmail,
                        text: $clientEmail
                    )
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                }

                Section(StaticContent.AddInvoice.invoiceDetails) {
                    TextField(
                        StaticContent.AddInvoice.invoiceNumber,
                        text: $invoiceNumber
                    )

                    TextField(
                        StaticContent.AddInvoice.amount,
                        value: $amount,
                        format: .number
                    )
                    .keyboardType(.decimalPad)

                    DatePicker(
                        StaticContent.AddInvoice.invoiceDate,
                        selection: $dueDate,
                        displayedComponents: .date
                    )
                }
            }
            .navigationTitle(StaticContent.InvoiceDetail.editInvoice)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(StaticContent.AddInvoice.cancelButton) {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button(StaticContent.AddInvoice.saveButton) {
                        saveChanges()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}

// MARK: - Private Logic

extension EditInvoiceView {
    fileprivate var isValid: Bool {
        !clientName.trimmingCharacters(in: .whitespaces).isEmpty
            && !invoiceNumber.trimmingCharacters(in: .whitespaces).isEmpty
            && amount > 0
    }

    fileprivate func saveChanges() {
        invoice.clientName = clientName.trimmingCharacters(in: .whitespaces)
        invoice.clientEmail = clientEmail.trimmingCharacters(in: .whitespaces)
        invoice.invoiceNumber = invoiceNumber.trimmingCharacters(
            in: .whitespaces
        )
        invoice.amount = amount
        invoice.dueDate = dueDate
        do{
            try context.save()
        } catch {
            AnalyticsManager.shared.logError(error.localizedDescription)
        }

        

        dismiss()
    }
}
