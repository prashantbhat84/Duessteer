//
//  EditInvoiceView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 19/02/26.
//
import SwiftUI
import SwiftData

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
                
                Section("Client") {
                    TextField("Client Name", text: $clientName)
                    TextField("Client Email", text: $clientEmail)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                
                Section("Invoice Details") {
                    TextField("Invoice Number", text: $invoiceNumber)
                    
                    TextField("Amount", value: $amount, format: .number)
                        .keyboardType(.decimalPad)
                    
                    DatePicker(
                        "Due Date",
                        selection: $dueDate,
                        displayedComponents: .date
                    )
                }
            }
            .navigationTitle("Edit Invoice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}

// MARK: - Private Logic

private extension EditInvoiceView {
    
    var isValid: Bool {
        !clientName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !invoiceNumber.trimmingCharacters(in: .whitespaces).isEmpty &&
        amount > 0
    }
    
    func saveChanges() {
        invoice.clientName = clientName.trimmingCharacters(in: .whitespaces)
        invoice.clientEmail = clientEmail.trimmingCharacters(in: .whitespaces)
        invoice.invoiceNumber = invoiceNumber.trimmingCharacters(in: .whitespaces)
        invoice.amount = amount
        invoice.dueDate = dueDate
        
        try? context.save()
        
        dismiss()
    }
}


