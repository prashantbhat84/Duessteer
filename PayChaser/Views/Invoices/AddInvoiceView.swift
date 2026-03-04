//
//  AddInvoiceView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 14/02/26.
//

//import SwiftUI
//import SwiftData
//
//struct AddInvoiceView: View {
//    
//    @Environment(\.dismiss) private var dismiss
//    @Environment(\.modelContext) private var modelContext
//    
//    @State private var clientName = ""
//    @State private var invoiceNumber = ""
//    @State private var amount = ""
//    @State private var currency = "INR"
//    @State private var dueDate = Date()
//    @State private var clientEmail: String = ""
//    
//    var isFormValid: Bool {
//        !clientName.isEmpty &&
//        !invoiceNumber.isEmpty && !clientEmail.isEmpty &&
//        Double(amount) != nil
//    }
//    
//    var body: some View {
//        NavigationStack {
//            Form {
//                VStack(spacing: 28){
//                    Section(header: Text("Client Details").font(.subheadline).foregroundStyle(.secondary)) {
//                        TextField("Client Name", text: $clientName)
//                        TextField("Client Email", text: $clientEmail)
//                            .keyboardType(.emailAddress)
//                            .textInputAutocapitalization(.never)
//
//                        
//                    }
//                    
//                    Section(header: Text("Invoice Details").font(.subheadline).foregroundStyle(.secondary)) {
//                        TextField("Invoice Number", text: $invoiceNumber)
//                        
//                        TextField("Amount", text: $amount)
//                            .keyboardType(.decimalPad)
//                            .font(.system(size: 18, weight: .semibold))
//                        
//                        DatePicker("Due Date", selection: $dueDate, displayedComponents: .date)
//                    }
//                }
//               
//            }
//            .navigationTitle("Add Invoice")
//            .toolbar {
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Save Invoice") {
//                        saveInvoice()
//                    }
//                    .buttonStyle(.borderedProminent)
//                    .frame(maxWidth: .infinity)
//                    .controlSize(.large)
//                    .disabled(!isFormValid)
//                }
//                
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") {
//                        dismiss()
//                    }
//                }
//            }
//        }
//    }
//    
//    private func saveInvoice() {
//        guard let amountDouble = Double(amount) else { return }
//        
//        let invoice = Invoice(
//            clientName: clientName,
//            invoiceNumber: invoiceNumber,
//            amount: amountDouble,
//            clientEmail: clientEmail,
//            currency: currency,
//            dueDate: dueDate
//        )
//        
//        modelContext.insert(invoice)
//        try? modelContext.save()
//        
//        dismiss()
//    }
//}
import SwiftUI
import SwiftData

struct AddInvoiceView: View {
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var clientName = ""
    @State private var clientEmail = ""
    @State private var invoiceNumber = ""
    @State private var amount : Double?
    @State private var dueDate = Date()
    @State private var gracePeriod : Int?
    var currencySymbol: String {
        Locale.current.currencySymbol ?? "₹"
    }
    @State private var currency: String = Locale.current.currency?.identifier ?? "USD"
    
    // MARK: - Validation
    
    var isFormValid: Bool {
        guard
            !clientName.trimmingCharacters(in: .whitespaces).isEmpty,
            !clientEmail.trimmingCharacters(in: .whitespaces).isEmpty,
            !invoiceNumber.trimmingCharacters(in: .whitespaces).isEmpty,
            let amount,
            amount > 0
        else {
            return false
        }
        
        return true
    }
    
    var body: some View {
        NavigationStack {
            Form {
                
                // MARK: - Client Details
                
                Section {
                    TextField("Client Name", text: $clientName)
                        .textContentType(.name)
                        .submitLabel(.next)
                    
                    TextField("Client Email", text: $clientEmail)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .submitLabel(.next)
                } header: {
                    Text("Client Details")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                }
                
                // MARK: - Invoice Details
                
                Section {
                    TextField("Invoice Number", text: $invoiceNumber)
                        .submitLabel(.next)
                    
                    HStack {
                        Text(currencySymbol)
                            .foregroundStyle(.secondary)
                        
                        TextField("Amount", value: $amount, format: .number)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 18, weight: .semibold))
                    }
                    
                    DatePicker("Due Date",
                               selection: $dueDate,
                               displayedComponents: .date)
                    TextField("Grace Period in days", value: $gracePeriod, format: .number)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 18, weight: .semibold))
                } header: {
                    Text("Invoice Details")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                }
               
                
            }
            .navigationTitle("Add Invoice")
            .navigationBarTitleDisplayMode(.large)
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
    
    // MARK: - Save
    
    private func saveInvoice() {
        guard let amount else { return }
        
        let invoice = Invoice(
            clientName: clientName.trimmingCharacters(in: .whitespaces),
            invoiceNumber: invoiceNumber.trimmingCharacters(in: .whitespaces),
            amount: amount,
            clientEmail: clientEmail.trimmingCharacters(in: .whitespaces),
            currency: currency,
            dueDate: dueDate,
            gracePeriod: gracePeriod ?? 0
            
        )
        
        modelContext.insert(invoice)
        try? modelContext.save()        
        dismiss()
    }
}

