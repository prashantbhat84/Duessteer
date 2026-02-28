import SwiftUI

struct EscalationLadderView: View {
    let invoice: Invoice
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                
                // MARK: - Header Section
                VStack(alignment: .center, spacing: 4) {
                    Text("Escalation")
                        .font(.system(size: 22, weight: .bold))
                    
                    Text("Invoice #\(invoice.invoiceNumber) • \(invoice.formattedAmount)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Text("45 days overdue")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 10)

                // MARK: - Timeline Section
                VStack(alignment: .leading, spacing: 0) {
                    
                    // 1. Friendly Stage: Normal weight and soft blue
                    TimelineRow(
                        title: "Friendly Reminder",
                        subtitle: "Monitoring started",
                        status: .completed,
                        seriousness: .friendly
                    )

                    // 2. Firm Stage: Medium weight and slightly darker node
                    TimelineRow(
                        title: "Firm Reminder",
                        subtitle: "Sent on 27th Feb 2026",
                        status: .completed,
                        seriousness: .firm
                    )

                    // 3. Final Notice Stage: Bold label with specific supporting line
                    TimelineRow(
                        title: "Final Notice",
                        subtitle: "Sent on 1st March 2026",
//                        customSubtext: "Final reminder before formal demand.",
                        status: .completed,
                        seriousness: .finalNotice,
                        buttonTitle: "Send Final Notice",
                        isButtonEnabled: true,
//                        buttonAction: {
//                            handleEscalationButton()
//                        },
//                        fontSize: 15,
                        
                    )

                    // 4. Formal Demand Stage: Firm tone, +1pt size, and extra spacing
                    TimelineRow(
                        title: "Formal Demand",
                        subtitle: "Sent on 5th March 2026",
//                        customSubtext: "Formal demand prior to external action.",
                        status: .completed,
                        seriousness: .formalDemand,
                        isLast: true,
                        buttonTitle: "Send Formal Demand",
                        
                                                buttonAction: {
                                                    handleEscalationButton()
                                                },
                                                fontSize: 15,
                        
//                        extraTopSpacing: // 🔹 Increased spacing before node
                    )
                }
                .padding(.vertical, 10)
                
                Divider()
                    .padding(.vertical, 10)
                
                // MARK: - Next Steps / Action Section
                VStack(spacing: 12) {
                    Text("Escalation Completed")
                        .font(.system(size: 18, weight: .bold))
                    Text("All structured reminders have been sent")
                        .font(.system(size: 12,weight: .regular))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 20)
                        .padding(.bottom,5)
                    Text("Next Steps")
                        .font(.system(size: 16, weight: .bold))
                    
//                     Restored External Help Button
                    Button(action: {
                        handleProfessionalAssistance()
                    }) {
                        Text("Seek Professional Assistance")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(red: 25/255, green: 43/255, blue: 76/255))
                            .cornerRadius(8)
                    }
                    
                    Button(action: {
                        markAsPaid()
                    }) {
                        Text("Mark as Paid")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 30)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                    }
                }
            }
            .padding(24)
            .background(Color.white)
            .cornerRadius(24)
            .shadow(color: Color.black.opacity(0.05), radius: 20, x: 0, y: 10)
            .padding()
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Private Functions
    
    private func handleEscalationButton() {
        print("Escalation Action Triggered")
    }
    
    private func handleProfessionalAssistance() {
        print("Redirecting to Professional Assistance")
    }
    
    private func markAsPaid() {
        print("Invoice marked as paid")
    }
}
