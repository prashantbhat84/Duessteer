 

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
    @State private var gracePeriod: Int = 0
    @State private var clientType: Invoice.ClientType = .newClient
    
    var currencySymbol: String {
        Locale.current.currencySymbol ?? "$"
    }
    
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
                    HStack {
                        Text(StaticContent.AddInvoice.clientName)
                        Spacer()
                        TextField(StaticContent.AddInvoice.clientName, text: $clientName)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text(StaticContent.AddInvoice.clientEmail)
                        Spacer()
                        TextField(StaticContent.AddInvoice.required, text: $clientEmail)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Picker(StaticContent.AddInvoice.paymentBehaviour, selection: $clientType) {
                            ForEach(Invoice.ClientType.allCases) { type in
                                Text(type.rawValue).tag(type)
                            }
                        }
                        .pickerStyle(.navigationLink)
                        
                        Text(StaticContent.AddInvoice.helperTextforPaymentBehavior)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.leading, 2)
                    }
                    .padding(.vertical, 4)
                    
                } header: {
                    Text(StaticContent.AddInvoice.clientDetails)
                        
                }
                
                // MARK: - Invoice Details
                Section {
                    HStack {
                        Text(StaticContent.AddInvoice.invoiceNumber)
                        Spacer()
                        TextField(StaticContent.AddInvoice.invoiceNumberPlaceHolderText, text: $invoiceNumber)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text(StaticContent.AddInvoice.amount)
                        Spacer()
                        Text(currencySymbol)
                            .foregroundStyle(.secondary)
                        TextField(StaticContent.AddInvoice.amountPlaceHolderText, value: $amount, format: .number.precision(.fractionLength(0...2)))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .font(.system(size: 17, weight: .semibold))
                            .fixedSize()
                    }
                    
                    DatePicker(StaticContent.AddInvoice.invoiceDate, selection: $dueDate, displayedComponents: .date)
                    
                    HStack {
                        Text(StaticContent.AddInvoice.gracePeriod)
                        Spacer()
                        HStack(spacing: 0) {
                            Button(action: { if gracePeriod > 0 { gracePeriod -= 1 } }) {
                                Image(systemName: "minus").font(.system(size: 14, weight: .bold))
                                    .padding(.horizontal, 12).padding(.vertical, 8)
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(gracePeriod > 0 ? .primary : .secondary)
                            
                            Divider().frame(height: 20)
                            
                            Text("\(gracePeriod) \(StaticContent.AddInvoice.days)")
                                .font(.system(size: 17, weight: .medium))
                                .frame(minWidth: 35).multilineTextAlignment(.center)
                            
                            Divider().frame(height: 20)
                            
                            Button(action: { gracePeriod += 1 }) {
                                Image(systemName: "plus").font(.system(size: 14, weight: .bold))
                                    .padding(.horizontal, 12).padding(.vertical, 8)
                            }
                            .buttonStyle(.plain)
                        }
                        .background(Color(UIColor.systemGray6))
                        .cornerRadius(8)
                    }
                    .padding(.vertical, 2)
                    
                } header: {
                    Text(StaticContent.AddInvoice.invoiceDetails)
                }
            }
            .tint(.primary)
            .navigationTitle(StaticContent.Navigation.AddInvoiceTitle)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(StaticContent.AddInvoice.cancelButton) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(StaticContent.AddInvoice.addInvoiceButton) { saveInvoice() }
                        .disabled(!isFormValid)
                }
            }
        }
    }
    
    private func saveInvoice() {
        guard let amount else { return }
        let invoice = Invoice(
            clientName: clientName,
            invoiceNumber: invoiceNumber,
            amount: amount,
            clientEmail: clientEmail,
            currency: Locale.current.currency?.identifier ?? "USD",
            dueDate: dueDate,
            gracePeriod: gracePeriod,
            clientType: clientType
        )
        modelContext.insert(invoice)
        invoice.addCreatedEvent()
        dismiss()
    }
}
