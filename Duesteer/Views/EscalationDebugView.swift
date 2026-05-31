import SwiftUI

struct EscalationDebugView: View {
    private let engine = RecoveryEngine()

    // MARK: - Debug State
    @State private var stage: EscalationStage = .awaitingPayment
    @State private var clientType: Invoice.ClientType = .newClient
    @State private var daysFromDue: Int = 3
    @State private var grace: Int = 0
    @State private var paid = false
    @State private var isTestMode = true
    @State private var lastEscDays: Int = -1
    
    // Deadline & Pause State
    @State private var includeDeadline = false
    @State private var deadlineOffset = 7
    @State private var isPaused = false
    @State private var pauseReason: Invoice.PauseReason = .manual
    
    // Result State
    @State private var result: RecoveryState?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    configurationSection
                    stageSection
                    pauseSection
                    timingSection
                    escalationSection
                    deadlineSection
                    
                    Button(action: evaluate) {
                        Text("Evaluate Engine")
                            .frame(maxWidth: .infinity)
                            .bold()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
                .padding()
            }
            
            .sheet(item: $result) { state in
                EscalationResultView(state: state)
            }
        }
    }

    private var stageSection: some View {
        VStack(alignment: .leading, spacing: 10) {
//            Text("Escalation Stage").font(.headline)
            
            Picker("Stage", selection: $stage) {
                ForEach(EscalationStage.allCases) { stage in
                    // Use the displayName computed property from your model
                    Text(stage.displayName).tag(stage)
                }
            }
            .pickerStyle(.menu)
        }
        .cardStyle()
    }
    // MARK: - Subviews

    private var configurationSection: some View {
        VStack(alignment: .leading, spacing: 8) {
//            Text("Configuration").font(.headline)
            
            Picker("Client Type", selection: $clientType) {
                ForEach(Invoice.ClientType.allCases) { type in
                    Text(type.rawValue).tag(type)
                }
            }
            .pickerStyle(.menu) // Sets the dropdown appearance
            
            Toggle("Enable Test Mode", isOn: $isTestMode)
        }
        .cardStyle()
    }

    private var pauseSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Pause Status").font(.headline)
            Toggle("Paused", isOn: $isPaused)
            
            if isPaused {
                Picker("Reason", selection: $pauseReason) {
                    ForEach(Invoice.PauseReason.allCases, id: \.self) { reason in
                        Text(reason.rawValue.capitalized).tag(reason)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
        .cardStyle()
    }

    private var timingSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Timing").font(.headline)
            Stepper("Days From Due: \(daysFromDue)", value: $daysFromDue, in: -30 ... 120)
            Stepper("Grace Period: \(grace)", value: $grace, in: 0 ... 30)
            Toggle("Paid", isOn: $paid)
        }
        .cardStyle()
    }

    private var escalationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Escalation").font(.headline)
            Stepper(
                lastEscDays < 0 ? "Last Escalation: Never" : "Last Escalation: \(lastEscDays)d",
                value: $lastEscDays,
                in: -1 ... 30
            )
        }
        .cardStyle()
    }
    
    private var deadlineSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Formal Demand Deadline").font(.headline)
            Toggle("Include Deadline", isOn: $includeDeadline)
            if includeDeadline {
                Stepper("Offset: \(deadlineOffset)", value: $deadlineOffset, in: -10 ... 30)
            }
        }
        .cardStyle()
    }

    // MARK: - Logic

    private func evaluate() {
//        let invoice = Invoice.makeTestInvoice(
//            stage: stage,
//            clientType: clientType,
//            daysFromDueDate: daysFromDue,
//            gracePeriodDays: grace,
//            paid: paid,
//            lastEscalationDaysAgo: lastEscDays >= 0 ? lastEscDays : nil,
//            formalDeadlineDaysFromNow: includeDeadline ? deadlineOffset : nil,
//            isPaused: isPaused,
//            pauseReason: pauseReason
//        )
//
//        // Pass the overrideUnits only if test mode is enabled
//        let override = isTestMode ? lastEscDays : nil
//        
//        result = engine.evaluate(invoice: invoice, overrideUnits: override)
    }
}
