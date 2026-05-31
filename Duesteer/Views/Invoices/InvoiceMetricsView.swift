import SwiftUI

struct InvoiceMetricsView: View {
    let invoices: [Invoice]
    var activeInvoices: [Invoice] {
        invoices.filter { $0.deletedAt == nil && $0.paidAt == nil }
    }
    var lostInvoices: [Invoice] {
        return invoices.filter { $0.deletedAt != nil }
    }
    var paidInvoices : [Invoice] {
        return invoices.filter { $0.paidAt != nil }
    }
    var recoveredAmount: Double {
        paidInvoices.reduce(0) { total, invoice in
            total + invoice.amount
        }
    }

    var pendingAmount: Double {
        activeInvoices.reduce(0) { total, invoice in
            total + invoice.amount
        }
    }

    var lostAmount: Double {
        lostInvoices.reduce(0) { total, invoice in
            total + invoice.amount
        }
    }
        
    init(invoices: [Invoice] = []) {
        self.invoices = invoices
    }
   
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current

        return formatter.string(from: NSNumber(value: amount)) ?? "\(amount)"
    }
    var body: some View {
        HStack(spacing: 0) {
            
            MetricItemView(
                title: "Recovered",
                amount: formatCurrency(recoveredAmount),
                color: .green
            )
            
            Divider()
                .frame(height: 40)
            
            MetricItemView(
                title: "Pending",
                amount: formatCurrency(pendingAmount),
                color: .gray
            )
            
            Divider()
                .frame(height: 32)
            
            MetricItemView(
                title: "Lost",
                amount: formatCurrency(lostAmount),
                color: .red
            )
        }
        .padding(.vertical, 14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .padding(.horizontal, 2)
    }
}

private struct MetricItemView: View {
    
    let title: String
    let amount: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            
            Text(title)
        
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            
            Text(amount)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.55)
                .allowsTightening(true)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ZStack {
        Color(.systemGray6)
            .ignoresSafeArea()
        
        VStack {
            InvoiceMetricsView()
                .padding()
            
            Spacer()
        }
    }
}
