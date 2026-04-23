import SwiftUI

struct StatusHeaderView: View {
    let invoice: Invoice
    let state: RecoveryState

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(invoice.clientName)
                .font(.headline)

            Text(invoice.invoiceNumber)
                .font(.largeTitle)
                .bold()

            if invoice.paidAt == nil && state.daysOverdue > 0 && invoice.deletedAt == nil {
                Text("\(state.daysOverdue) \(StaticContent.RowView.daysOverDue)")
                    .font(.title3)
                    .bold()
                    .foregroundStyle(urgencyColor)
            }else if invoice.deletedAt != nil {
                VStack(alignment:.leading, spacing: 4) {
                    HStack(spacing: 6) {
//                        Text("\(StaticContent.InvoiceList.invoiceArchived)")
//                            .font(.caption)
//                            .padding(.horizontal, 8)
//                            .padding(.vertical, 4)
//                            .background(Color.orange.opacity(0.15))
//                            .foregroundColor(.orange)
//                            .cornerRadius(6)
                        StatusBadge(title: StaticContent.InvoiceList.invoiceArchived, color: .orange)
                        
                        Text("\(invoice.archiveCategory.displayName)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                      
                    }
                    if let note = invoice.archiveNote, !note.isEmpty {
                        Text("\(note)")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                            .lineLimit(12)
                    }
                }
                
            }else  {
           
//                            Text("Stage: \(StaticContent.InvoiceList.invoiceMarkedComplete)")
//                                .font(.subheadline)
//                                .foregroundStyle(.secondary)
//                Text("\( StaticContent.InvoiceList.invoiceMarkedComplete)")
//                    .font(.caption)
//                    .padding(.horizontal, 8)
//                    .padding(.vertical,4)
//                    .background(Color.green.opacity(0.15))
//                    .foregroundColor(.green)
//                    .cornerRadius(6)
                StatusBadge(title: StaticContent.InvoiceList.invoiceMarkedComplete, color: .green)
                Text("\(invoice.paidAtDisplay)")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }


        }
    }

    private var urgencyColor: Color {
        switch state.urgency {
        case .none: return .secondary
        case .low: return .yellow
        case .medium: return .orange
        case .high: return .red
        }
    }
}

