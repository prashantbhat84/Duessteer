import SwiftUI

enum SeriousnessLevel {
    case friendly, firm, finalNotice, formalDemand
}

enum StepStatus {
    case completed, active, pending, last
}

struct TimelineRow: View {
    let title: String
    var subtitle: String? = nil
    var customSubtext: String? = nil  // New property for specific stage notes
    let status: StepStatus
    let seriousness: SeriousnessLevel
    var isLast: Bool = false

    // Formatting & Action properties
    var buttonTitle: String? = nil
    var isButtonEnabled: Bool = true
    var buttonAction: (() -> Void)? = nil
    var fontSize: CGFloat = 12
    var extraTopSpacing: CGFloat = 0  // Used to increase gap before specific nodes

    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            // MARK: - Icon and Connector Column

            VStack(spacing: 0) {
                // Allows for extra spacing above the node (used for Formal Demand)
                Spacer().frame(height: extraTopSpacing)

                statusIcon
                    .zIndex(1)

                if !isLast {
                    Rectangle()
                        .fill(
                            status == .completed
                                ? seriousnessColor
                                : seriousnessColor.opacity(0.3)
                        )
                        .frame(width: 2)
                }
            }

            // MARK: - Text Content Column

            VStack(alignment: .leading, spacing: 2) {
                // Gap adjustment for text to match the node spacing
                Spacer().frame(height: extraTopSpacing)

                Text(title)
                    .font(
                        .system(
                            size: seriousness == .formalDemand ? 16 : 15,
                            weight: titleWeight
                        )
                    )
                    .foregroundColor(
                        status == .pending || status == .last
                            ? .secondary : .primary
                    )

                // GUIDELINE: Firmer subtext (Smaller but Darker/Medium weight)
                if let subtext = customSubtext {
                    Text(subtext)
                        .font(.system(size: 11, weight: .medium))  // Firmer weight
                        .foregroundColor(Color.blue)  // Darker than standard secondary
                        .padding(.bottom, 2)
                }

                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }

                if status == .active, let buttonTitle = buttonTitle {
                    Button(action: { buttonAction?() }) {
                        Text(buttonTitle)
                            .font(.system(size: fontSize, weight: .heavy))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                isButtonEnabled ? Color.blue : Color.gray
                            )
                            .cornerRadius(8)
                    }
                    .disabled(!isButtonEnabled)
                    .padding(.top, 12)
                }
            }
            .padding(.top, 2)
            .padding(.bottom, isLast ? 0 : (status == .active ? 45 : 25))

            Spacer()
        }
    }

    private var titleWeight: Font.Weight {
        switch seriousness {
        case .friendly: return .regular
        case .firm: return .medium
        case .finalNotice, .formalDemand: return .bold
        }
    }

    private var seriousnessColor: Color {
        switch seriousness {
        case .friendly: return Color.blue.opacity(0.4)
        case .firm: return Color.blue.opacity(0.7)
        case .finalNotice, .formalDemand: return Color.blue
        }
    }

    @ViewBuilder
    private var statusIcon: some View {
        switch status {
        case .completed:
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.blue)
                .font(.system(size: 24))
                .background(Circle().fill(.white))
        case .active:
            ZStack {
                Circle().fill(Color.blue).frame(width: 22, height: 22)
                Circle().fill(Color.white).frame(width: 8, height: 8)
            }.frame(width: 24, height: 24)
        case .pending, .last:
            Circle()
                .stroke(seriousnessColor.opacity(0.5), lineWidth: 4)
                .frame(width: 22, height: 22)
                .background(Circle().fill(.white))
        }
    }
}
