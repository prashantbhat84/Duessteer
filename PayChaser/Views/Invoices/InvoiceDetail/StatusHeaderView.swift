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
            
            if  invoice.paidAt == nil  && state.daysOverdue > 0  && invoice.deletedAt == nil {
                Text("\(state.daysOverdue) \(StaticContent.RowView.daysOverDue)")
                    .font(.title3)
                    .bold()
                    .foregroundStyle(urgencyColor)
            }
            
            Text("Stage: \(invoice.deletedAt != nil ? StaticContent.InvoiceList.invoiceArchived : (invoice.paidAt != nil ? StaticContent.InvoiceList.invoiceMarkedComplete : state.currentStage.displayName))")
                .font(.subheadline)
                .foregroundStyle(.secondary)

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

