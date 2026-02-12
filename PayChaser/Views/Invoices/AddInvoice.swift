//
//  AddInvoice.swift
//  PayChaser
//
//  Created by Prashant Bhat on 12/02/26.
//
import SwiftUI
import SwiftData

struct AddInvoiceView: View {

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var clientName: String = ""
    @State private var amount: String = ""
    @State private var currency: String = Locale.current.currency?.identifier ?? "USD"
    @State private var dueDate: Date = Date()

    var isFormValid: Bool {
        !clientName.isEmpty &&
        Double(amount) != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Client") {
                    TextField("Client Name", text: $clientName)
                }

                Section("Amount") {
                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)

                    TextField("Currency", text: $currency)
                        .textInputAutocapitalization(.characters)
                }

                Section("Due Date") {
                    DatePicker("Due Date", selection: $dueDate, displayedComponents: .date)
                }
            }
            .navigationTitle("Add Invoice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveInvoice()
                    }
                    .disabled(!isFormValid)
                }
            }
        }
    }

    private func saveInvoice() {
        guard let amountValue = Double(amount) else { return }

        let newInvoice = Invoice(
            clientName: clientName,
            amount: amountValue,
            currency: currency,
            dueDate: dueDate
        )

        context.insert(newInvoice)
        dismiss()
    }
}

