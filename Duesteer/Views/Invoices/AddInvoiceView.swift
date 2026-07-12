import SwiftData
import SwiftUI

struct AddInvoiceView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(AppConfigViewModel.self)
    private var appConfig
    @Environment(UserViewModel.self)
    private var userViewModel
    @Environment(SubscriptionManager.self)
    private var subscriptionManager

    @State private var clientName = ""
    @State private var companyName = ""
    @State private var clientEmail = ""
    @State private var invoiceNumber = ""
    @State private var amount: Double?
    @State private var dueDate = Date()
    @State private var gracePeriod: Int = 0
    @State private var emailError: String?
    @State private var emailValidationWorkItem: DispatchWorkItem?
    @State private var clientType: Invoice.ClientType = .newClient

    var currencySymbol: String {
        Locale.current.currencySymbol ?? "$"
    }

    var isAmountValid: Bool {
        guard let amount else { return false }
        return amount > 0
    }
    var isClientNameValid: Bool {
        let name = clientName.trimmingCharacters(in: .whitespaces)
        return name.count >= 2
    }
    var isInvoiceNumberValid: Bool {
        let number = invoiceNumber.trimmingCharacters(in: .whitespaces)
        return number.count >= 3
    }

    var isFormValid: Bool {
        isClientNameValid && isEmailValid(clientEmail) && isInvoiceNumberValid
            && isAmountValid
    }

    var body: some View {
        NavigationStack {
            Form {
                // MARK: - Client Details

                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(StaticContent.AddInvoice.clientName)
                            Spacer()
                            TextField(
                                StaticContent.AddInvoice.clientName,
                                text: $clientName
                            )
                            .multilineTextAlignment(.trailing)
                        }
                        if !isClientNameValid && !clientName.isEmpty {
                            Text(StaticContent.AddInvoice.invalidClientNameMessage)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }

                    HStack {
                        Text(StaticContent.AddInvoice.organization)
                        Spacer()
                        TextField(
                            StaticContent.AddInvoice.organizationPlaceHolderText,
                            text: $companyName
                        )
                        .multilineTextAlignment(.trailing)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(StaticContent.AddInvoice.clientEmail)
                            Spacer()
                            TextField(
                                StaticContent.AddInvoice.required,
                                text: $clientEmail
                            )
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .multilineTextAlignment(.trailing)
                            .onChange(of: clientEmail) {
                                emailValidationWorkItem?.cancel()

                                let workItem = DispatchWorkItem {
                                    validateEmail()
                                }

                                emailValidationWorkItem = workItem

                                DispatchQueue.main.asyncAfter(
                                    deadline: .now() + 0.5,
                                    execute: workItem
                                )
                            }
                        }
                        if let emailError {
                            Text(emailError)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Picker(
                            StaticContent.AddInvoice.paymentBehaviour,
                            selection: $clientType
                        ) {
                            ForEach(Invoice.ClientType.allCases) { type in
                                Text(type.rawValue).tag(type)
                            }
                        }
                        .pickerStyle(.navigationLink)

                        Text(
                            StaticContent.AddInvoice
                                .helperTextforPaymentBehavior
                        )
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
                    VStack {
                        HStack {
                            Text(StaticContent.AddInvoice.invoiceNumber)
                            Spacer()
                            TextField(
                                StaticContent.AddInvoice
                                    .invoiceNumberPlaceHolderText,
                                text: $invoiceNumber
                            )
                            .multilineTextAlignment(.trailing)
                        }
                        if !isInvoiceNumberValid && !invoiceNumber.isEmpty {
                            Text(
                                StaticContent.AddInvoice.invalidInvoiceNumberMessage
                            )
                            .font(.caption)
                            .foregroundColor(.red)
                        }
                    }

                    VStack {
                        HStack {
                            Text(StaticContent.AddInvoice.amount)
                            Spacer()
                            Text(currencySymbol)
                                .foregroundStyle(.secondary)
                            TextField(
                                StaticContent.AddInvoice.amountPlaceHolderText,
                                value: $amount,
                                format: .number.precision(
                                    .fractionLength(0...2)
                                )
                            )
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .font(.system(size: 17, weight: .semibold))
                            .fixedSize()
                        }
                        if !isAmountValid && amount != nil {
                            Text(
                                StaticContent.AddInvoice.invalidAmountMessage
                            )
                            .font(.caption)
                            .foregroundColor(.red)
                        }
                    }

                    DatePicker(
                        StaticContent.AddInvoice.invoiceDate,
                        selection: $dueDate,
                        displayedComponents: .date
                    )

                    HStack {
                        Text(StaticContent.AddInvoice.gracePeriod)
                        Spacer()
                        HStack(spacing: 0) {
                            Button(action: {
                                if gracePeriod > 0 { gracePeriod -= 1 }
                            }) {
                                Image(systemName: "minus").font(
                                    .system(size: 14, weight: .bold)
                                )
                                .padding(.horizontal, 12).padding(.vertical, 8)
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(
                                gracePeriod > 0 ? .primary : .secondary
                            )

                            Divider().frame(height: 20)

                            Text(
                                "\(gracePeriod) \(StaticContent.AddInvoice.days)"
                            )
                            .font(.system(size: 17, weight: .medium))
                            .frame(minWidth: 35).multilineTextAlignment(.center)

                            Divider().frame(height: 20)

                            Button(action: { gracePeriod += 1 }) {
                                Image(systemName: "plus").font(
                                    .system(size: 14, weight: .bold)
                                )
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
                    Button(StaticContent.AddInvoice.addInvoiceButton) {
                        saveInvoice()
                    }
                    .disabled(!isFormValid)
                }
            }
        }
    }
    private func isEmailValid(_ email: String) -> Bool {
        let trimmed = email.trimmingCharacters(in: .whitespaces)
        let regex = #"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(
            with: trimmed
        )
    }
    func validateEmail() {
        let email = clientEmail.trimmingCharacters(in: .whitespaces)

        if email.isEmpty {
            emailError = nil
            return
        }

        emailError = isEmailValid(email) ? nil : StaticContent.AddInvoice.invalidEmailMessage
    }
    private func overdueNotificationDate(
        dueDate: Date,
        gracePeriod: Int
    ) -> Date? {
        let calendar = Calendar.current

        // Remove any time accidentally stored with the due date.
        let dueDay = calendar.startOfDay(for: dueDate)

        // Invoice becomes overdue after:
        // due date + grace-period days + one full day.
        guard let overdueDay = calendar.date(
            byAdding: .day,
            value: max(0, gracePeriod) + 1,
            to: dueDay
        ) else {
            return nil
        }

        return calendar.date(
            bySettingHour: 9,
            minute: 0,
            second: 0,
            of: overdueDay
        )
    }

    private func saveInvoice() {
        guard let amount else { return }
        let trimmedCompanyName = companyName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        let invoice = Invoice(
            clientName: clientName,
            companyName: trimmedCompanyName.isEmpty ? nil : trimmedCompanyName,
            invoiceNumber: invoiceNumber,
            amount: amount,
            clientEmail: clientEmail,
            currency: Locale.current.currency?.identifier ?? "USD",
            dueDate: dueDate,
            gracePeriod: gracePeriod,
            clientType: clientType

        )
        modelContext.insert(invoice)
        if subscriptionManager.hasActiveSubscription {
            invoice.escalationUnlocked = true
        } else if userViewModel.usedWorkflowCount < appConfig.freeInvoiceLimit {
            invoice.escalationUnlocked = true
            userViewModel.increaseUsedWorkflowCount()
        } else {
            invoice.escalationUnlocked = false
        }

        invoice.addCreatedEvent()
        
        // Compute app name on the main actor to avoid crossing isolation boundaries inside Task
        let fallbackAppName = StaticContent.AddInvoice.fallbackAppName
        let computedAppName: String = (Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String) ?? fallbackAppName
        
//        Task {
//            let appName = computedAppName
//
//            let nextDay = Calendar.current.date(
//                byAdding: .day,
//                value: 1,
//                to: invoice.dueDate
//            )!
//
//            let allowed = await NotificationManager.shared.ensurePermission()
//            if allowed, nextDay > Date() {
//                NotificationManager.shared.schedule(
//                    identifier: "\(invoice.id)_add",
//                    title: StaticContent.AddInvoice.invoiceOverdueNotificationTitle,
//                    body: StaticContent.AddInvoice.invoiceOverdueNotificationBody(
//                        invoiceNumber: invoice.invoiceNumber,
//                        formattedAmount: invoice.formattedAmount,
//                        appName: appName
//                    ),
//                    fireDate: nextDay,
//                    invoiceId: invoice.id
//                )
//            }
//        }
        let notificationDate = overdueNotificationDate(
            dueDate: invoice.dueDate,
            gracePeriod: invoice.gracePeriod
        )

        Task {
            // Always ask for notification permission when an invoice is added,
            // even if this particular invoice is already overdue. Otherwise the
            // OS prompt never fires on a fresh install where the first invoices
            // are back-dated for testing.
            let allowed = await NotificationManager.shared.ensurePermission()

            guard
                let notificationDate,
                notificationDate > Date()
            else {
                // The invoice is already overdue or today's 9 AM has passed.
                // Do not schedule an obsolete notification.
                return
            }

            guard allowed else {
                return
            }

            NotificationManager.shared.schedule(
                identifier: "\(invoice.id)_add",
                title: StaticContent.AddInvoice.invoiceOverdueNotificationTitle,
                body: StaticContent.AddInvoice.invoiceOverdueNotificationBody(
                    invoiceNumber: invoice.invoiceNumber,
                    formattedAmount: invoice.formattedAmount,
                    appName: computedAppName
                ),
                fireDate: notificationDate,
                invoiceId: invoice.id
            )
        }
       
        AnalyticsManager.shared.capture(.invoiceCreated, screen: .addInvoice, properties: [
            StaticContent.InvoiceList.emailLabel : userViewModel.email,
            StaticContent.InvoiceList.screenLabel: StaticContent.AddInvoice.screenLabelValue,
            StaticContent.postHogScreenLabel: StaticContent.AddInvoice.postHogLabelValue,
            StaticContent.AddInvoice.amount: "\(invoice.amount)",
            StaticContent.currency: invoice.currency.description,
            StaticContent.postHogInvoiceNumber: invoice.invoiceNumber,
            StaticContent.freeInvoiceCount: "\(userViewModel.usedWorkflowCount)"
        ]
        )
        
        dismiss()
    }
}

