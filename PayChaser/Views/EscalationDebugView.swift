import SwiftUI

struct EscalationDebugView: View {

    private let engine = RecoveryEngine()

    // MARK: Debug Controls

    @State private var stage: EscalationStage = .awaitingPayment
    @State private var daysFromDue: Int = 3
    @State private var grace: Int = 0
    @State private var paid = false

    @State private var lastEscDays: Int = -1

    @State private var includeDeadline = false
    @State private var deadlineOffset = 7

    @State private var result: RecoveryState?

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(spacing: 14) {

                    stageCard
                    timingCard
                    escalationCard
                    deadlineCard
                    resultCard

                }
                .padding()
            }
//            .navigationTitle("Engine Debug")
//            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: Stage Card

    private var stageCard: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Stage")
                .font(.headline)

            Picker("", selection: $stage) {

                ForEach(EscalationStage.allCases, id: \.self) { stage in
                    Text(stage.displayName)
                        .tag(stage)
                }
            }
            .pickerStyle(.menu)
        }
        .cardStyle()
    }

    // MARK: Timing Card

    private var timingCard: some View {

        VStack(alignment: .leading, spacing: 10) {

            Text("Timing")
                .font(.headline)

            Stepper(
                "Days From Due: \(daysFromDue)",
                value: $daysFromDue,
                in: -30...120
            )

            Stepper(
                "Grace Period: \(grace)",
                value: $grace,
                in: 0...30
            )

            Toggle("Paid", isOn: $paid)
        }
        .cardStyle()
    }

    // MARK: Escalation Card

    private var escalationCard: some View {

        VStack(alignment: .leading, spacing: 10) {

            Text("Escalation")
                .font(.headline)

            Stepper(
                lastEscDays < 0
                    ? "Last Escalation: Never"
                    : "Last Escalation: \(lastEscDays)d",
                value: $lastEscDays,
                in: -1...30
            )

            Button("Evaluate Engine") {
                evaluate()
            }
            .buttonStyle(.borderedProminent)
        }
        .cardStyle()
    }

    // MARK: Deadline Card

    private var deadlineCard: some View {

        VStack(alignment: .leading, spacing: 10) {

            Text("Formal Demand Deadline")
                .font(.headline)

            Toggle("Include Deadline", isOn: $includeDeadline)

            if includeDeadline {

                Stepper(
                    "Offset: \(deadlineOffset)",
                    value: $deadlineOffset,
                    in: -10...30
                )
            }
        }
        .cardStyle()
    }

    // MARK: Result Card

    private var resultCard: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Engine Result")
                .font(.headline)

            if let r = result {

                DebugRow("Stage", r.currentStage.displayName)
                DebugRow("Next", r.nextRecommendedStage?.displayName ?? "-")
                DebugRow("Days Overdue", "\(r.daysOverdue)")
                DebugRow("Urgency", "\(r.urgency)")
                DebugRow("Can Escalate", "\(r.canEscalate)")
                DebugRow("External Action", "\(r.externalActionAvailable)")
                DebugRow("Reason", r.recommendationReason)

            } else {

                Text("Tap Evaluate")
                    .foregroundColor(.secondary)
            }
        }
        .cardStyle()
    }

    // MARK: Evaluate Engine

    private func evaluate() {

//        let invoice = Invoice.makeTestInvoice(
//            stage: stage,
//            daysFromDueDate: daysFromDue,
//            gracePeriodDays: grace,
//            paid: paid,
//            lastEscalationDaysAgo: lastEscDays >= 0 ? lastEscDays : nil,
//            formalDeadlineDaysFromNow: includeDeadline ? deadlineOffset : nil
//        )
//
//        result = engine.evaluate(invoice: invoice)
        print("result")
    }
}

////////////////////////////////////////////////////////////
///
/// DEBUG ROW
///
////////////////////////////////////////////////////////////

struct DebugRow: View {

    let title: String
    let value: String

    init(_ title: String, _ value: String) {
        self.title = title
        self.value = value
    }

    var body: some View {

        HStack {

            Text(title)

            Spacer()

            Text(value)
                .foregroundColor(.secondary)
        }
    }
}

////////////////////////////////////////////////////////////
///
/// CARD STYLE
///
////////////////////////////////////////////////////////////

extension View {

    func cardStyle() -> some View {

        self
            .padding(12)
            .background(.thinMaterial)
            .cornerRadius(12)
    }
}
