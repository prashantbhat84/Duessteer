import StoreKit
import SwiftData
import SwiftUI

struct EscalationLadderView: View {
    let invoice: Invoice
    @State private var draft: EmailDraft?
    @State private var showMarkAsPaidConfirmation = false

    @Binding var path: NavigationPath

    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: EscalationViewModel

    @Environment(\.modelContext) private var context

    @Environment(\.requestReview) private var requestReview

    init(
        invoice: Invoice,
        path: Binding<NavigationPath>,
        context: ModelContext
    ) {
        self.invoice = invoice
        _path = path

        _viewModel = State(
            initialValue: EscalationViewModel(
                invoice: invoice
            )
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // MARK: - Header Section

                VStack(alignment: .center, spacing: 4) {

                    Text(StaticContent.EscalationLadder.escalation)
                        .font(.system(size: 22, weight: .bold))

                    Text(
                        "\(StaticContent.EscalationLadder.invoiceNumber)\(viewModel.invoice.invoiceNumber) • \(viewModel.invoice.formattedAmount)"
                    )
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)

                    Text(
                        "\(viewModel.recoveryState?.daysOverdue ?? 0) \(StaticContent.EscalationLadder.daysOverdue)"
                    )
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 10)

                // MARK: - Timeline Section

                VStack(alignment: .leading, spacing: 0) {

                    TimelineRow(
                        title: StaticContent.EscalationLadder.friendlyReminder,
                        subtitle: rowSubtitle(for: .friendlyReminder),
                        status: rowStatus(for: .friendlyReminder),
                        seriousness: .friendly,
                        buttonTitle:
                            viewModel.recoveryState?.nextRecommendedStage
                            == .friendlyReminder
                            ? StaticContent.EscalationLadder
                                .sendFriendlyReminder
                            : nil,
                        isButtonEnabled:
                            viewModel.recoveryState?.nextRecommendedStage
                            == .friendlyReminder,
                        buttonAction: {
                            handleEscalationButton()
                        }
                    )

                    TimelineRow(
                        title: StaticContent.EscalationLadder.firmReminder,
                        subtitle: rowSubtitle(for: .firmReminder),
                        status: rowStatus(for: .firmReminder),
                        seriousness: .firm,
                        buttonTitle:
                            viewModel.recoveryState?.nextRecommendedStage
                            == .firmReminder
                            ? StaticContent.EscalationLadder.sendFirmReminder
                            : nil,
                        isButtonEnabled:
                            viewModel.recoveryState?.nextRecommendedStage
                            == .firmReminder,
                        buttonAction: {
                            handleEscalationButton()
                        }
                    )

                    TimelineRow(
                        title: StaticContent.EscalationLadder.finalNotice,
                        subtitle: rowSubtitle(for: .finalNotice),
                        status: rowStatus(for: .finalNotice),
                        seriousness: .finalNotice,
                        buttonTitle:
                            viewModel.recoveryState?.nextRecommendedStage
                            == .finalNotice
                            ? StaticContent.EscalationLadder.finalNotice
                            : nil,
                        isButtonEnabled:
                            viewModel.recoveryState?.nextRecommendedStage
                            == .finalNotice,
                        buttonAction: {
                            handleEscalationButton()
                        }
                    )

                    TimelineRow(
                        title: StaticContent.EscalationLadder
                            .formalDemandLetter,
                        subtitle: rowSubtitle(for: .formalDemandLetter),
                        status: rowStatus(for: .formalDemandLetter),
                        seriousness: .formalDemand,
                        isLast: true,
                        buttonTitle:
                            viewModel.recoveryState?.nextRecommendedStage
                            == .formalDemandLetter
                            ? StaticContent.EscalationLadder.formalDemandLetter
                            : nil,
                        isButtonEnabled:
                            viewModel.recoveryState?.nextRecommendedStage
                            == .formalDemandLetter,
                        buttonAction: {
                            handleEscalationButton()
                        }
                    )
                }
                .padding(.vertical, 10)

                Divider()
                    .padding(.vertical, 10)

                // MARK: - Dynamic Action Section

                VStack(spacing: 12) {

                    if viewModel.recoveryState?.escalationExhausted == true {
                        exhaustedActionView
                    } else {
                        standardActionView
                    }

                    Button(action: { showMarkAsPaidConfirmation = true }) {

                        Text(StaticContent.InvoiceList.markAsPaidButton)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 30)
                                    .stroke(
                                        Color.gray.opacity(0.3),
                                        lineWidth: 1
                                    )
                            )
                    }
                }
            }
            .padding(24)
            .background(Color.white)
            .cornerRadius(24)
            .shadow(
                color: Color.black.opacity(0.05),
                radius: 20,
                x: 0,
                y: 10
            )
            .padding()
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $draft) { draft in

            EmailPreviewView(
                invoice: invoice,
                draft: draft,
                path: $path,
                onComplete: {
                    viewModel.performEscalation(context: context) {}
                    path = NavigationPath([invoice])
                },
                onEscalationSuccess: {
                    viewModel.performEscalation(context: context) {}
                    dismiss()
                },
                onExitToDetail: {
                    dismiss()
                }
            )

        }
        .sheet(isPresented: $showMarkAsPaidConfirmation) {
            MarkAsPaidConfirmationView(invoice: invoice) {
                markAsPaid()
            }
            .presentationDetents([.height(420)])
            .presentationDragIndicator(.hidden)
        }
    }

    // MARK: - Action View Variants

    private var standardActionView: some View {

        VStack(spacing: 8) {

            if viewModel.recoveryState?.externalActionAvailable == true {

                Button(action: { handleProfessionalAssistance() }) {

                    Text(StaticContent.EscalationLadder.takeExternalActionButton)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            Color(
                                red: 25 / 255,
                                green: 43 / 255,
                                blue: 76 / 255
                            )
                        )
                        .cornerRadius(8)
                }
            }
        }
    }

    private var exhaustedActionView: some View {

        VStack(spacing: 12) {

            Text(StaticContent.EscalationLadder.escalationCompleted)
                .font(.system(size: 18, weight: .bold))

            Text(viewModel.recoveryState?.recommendationReason ?? "")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .padding(.bottom, 5)

            Button(action: { handleProfessionalAssistance() }) {

                Text(
                    StaticContent.EscalationLadder.seekProfessionalAssistance
                )
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    Color(
                        red: 25 / 255,
                        green: 43 / 255,
                        blue: 76 / 255
                    )
                )
                .cornerRadius(8)
            }
        }
    }

    // MARK: - Logic Helpers

    private func rowStatus(
        for stage: EscalationStage
    ) -> StepStatus {

        if viewModel.invoice.escalationStageRaw >= stage.rawValue {
            return .completed
        } else if viewModel.recoveryState?.nextRecommendedStage == stage {
            return .active
        }

        return .pending
    }

    private func rowSubtitle(
        for stage: EscalationStage
    ) -> String {

        if viewModel.invoice.escalationStageRaw >= stage.rawValue {
            return StaticContent.EscalationLadder.actionSentStatus
        }

        if viewModel.recoveryState?.nextRecommendedStage == stage {
            return StaticContent.EscalationLadder.recommendationSendNow
        }

        return StaticContent.EscalationLadder.pendingStatus
    }

    // MARK: - Actions

    private func handleEscalationButton() {
        guard let recoveryState = viewModel.recoveryState else {
            return
        }
// create draft has two optional params overrideStage and overrideUrgency.
        guard
            let generatedDraft = EmailComposerService.createDraft(
                invoice: invoice,
                recoveryState: recoveryState,
            )
                
        else {
            return
        }
        draft = generatedDraft
    }

    private func handleProfessionalAssistance() {
        print("Redirecting to Professional Assistance")
    }

    private func markAsPaid() {

        invoice.markAsPaid()
        do{
            try context.save()
            viewModel.refreshState()
            let reviewEligible = AppReviewManager.shared.shouldRequestReview(for: invoice)
            
            if reviewEligible {
                // Delay so the system review sheet isn't swallowed by the navigation transition.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                    requestReview()
                    AppReviewManager.shared.recordAttempt()
                }
            }
            path = NavigationPath()
        }catch{
            AnalyticsManager.shared.logError(
                StaticContent.UserSettings.saveErrorMessage(error: error),
                screen: .settings,
                attributes: [
                    StaticContent.InvoiceList.emailLabel: UserDefaults.standard.string(
                        forKey: StaticContent.InvoiceList.userEmailDefaultsKey
                    ) ?? ""
                ]
            )
        }


    }
}
