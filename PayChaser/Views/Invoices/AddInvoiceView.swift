//
//  AddInvoiceView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 14/02/26.
//

import SwiftUI
import SwiftData

struct AddInvoiceView: View {
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var clientName = ""
    @State private var invoiceNumber = ""
    @State private var amount = ""
    @State private var currency = "INR"
    @State private var dueDate = Date()
    @State private var clientEmail: String = ""
    
    var isFormValid: Bool {
        !clientName.isEmpty &&
        !invoiceNumber.isEmpty && !clientEmail.isEmpty &&
        Double(amount) != nil
    }
    
    var body: some View {
        NavigationStack {
            Form {
                
                Section(header: Text("Client")) {
                    TextField("Client Name", text: $clientName)
                    TextField("Client Email", text: $clientEmail)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)

                    
                }
                
                Section(header: Text("Invoice Details")) {
                    TextField("Invoice Number", text: $invoiceNumber)
                    
                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)
                    


                    
                    DatePicker("Due Date", selection: $dueDate, displayedComponents: .date)
                }
            }
            .navigationTitle("Add Invoice")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveInvoice()
                    }
                    .disabled(!isFormValid)
                }
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func saveInvoice() {
        guard let amountDouble = Double(amount) else { return }
        
        let invoice = Invoice(
            clientName: clientName,
            invoiceNumber: invoiceNumber,
            amount: amountDouble,
            clientEmail: clientEmail,
            currency: currency,
            dueDate: dueDate
        )
        
        modelContext.insert(invoice)
        try? modelContext.save()
        
        dismiss()
    }
}
