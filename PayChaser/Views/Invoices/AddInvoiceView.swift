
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
    @State private var currency: String = Locale.current.currency?.identifier ?? StaticContent.AddInvoice.defaultCurrency
    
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
                    TextField(StaticContent.AddInvoice.clientName, text: $clientName)
                        .textContentType(.name)
                        .submitLabel(.next)
                    
                    TextField(StaticContent.AddInvoice.clientEmail, text: $clientEmail)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .submitLabel(.next)
                } header: {
                    Text(StaticContent.AddInvoice.clientDetails)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                }
                
                // MARK: - Invoice Details
                
                Section {
                    TextField(StaticContent.AddInvoice.invoiceNumber, text: $invoiceNumber)
                        .submitLabel(.next)
                    
                    HStack {
                        Text(currencySymbol)
                            .foregroundStyle(.secondary)
                        
                        TextField(StaticContent.AddInvoice.amount,
                                  value: $amount,
                                  format: .number.precision(.fractionLength(0...2))) // Limits to 2 decimal places
                            .keyboardType(.decimalPad)
                            .font(.system(size: 18, weight: .semibold))
                        
                    }
                    
                    DatePicker(StaticContent.AddInvoice.invoiceDate,
                               selection: $dueDate,
                               displayedComponents: .date)
                    TextField(StaticContent.AddInvoice.gracePeriod, value: $gracePeriod, format: .number)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 18, weight: .semibold))
                } header: {
                    Text(StaticContent.AddInvoice.invoiceDetails)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                }
               
                
            }
            .navigationTitle(StaticContent.AddInvoice.addInvoiceButton)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                
                ToolbarItem(placement: .cancellationAction) {
                    Button(StaticContent.AddInvoice.cancelButton) {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button(StaticContent.AddInvoice.addInvoiceButton) {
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
        invoice.addCreatedEvent()
        dismiss()
    }
}

