//
//  FollowupPreview.swift
//  PayChaser
//
//  Created by Prashant Bhat on 12/02/26.
//
import SwiftData
import SwiftUI

struct FollowUpPreviewView: View {
    let invoice: Invoice
    @Query private var settings: [UserSettings]
    @Environment(\.modelContext) private var context
    @State private var showingNameSheet = false
    @State private var tempName: String = ""

    var senderName: String {
        settings.first?.senderName ?? ""
    }

    private func saveName() {
        if let existing = settings.first {
            existing.senderName = tempName
        } else {
            let newSettings = UserSettings(senderName: tempName)
            context.insert(newSettings)
        }
        showingNameSheet = false
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(StaticContent.FollowupPreview.title)
                    .font(.title2)
                    .fontWeight(.semibold)

                Text(generatedMessage)
                    .font(.body)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                Spacer()
            }
            .padding()
        }
        .navigationTitle(StaticContent.FollowupPreview.navigationTitle)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if senderName.isEmpty {
                showingNameSheet = true
            }
        }

        .sheet(isPresented: $showingNameSheet) {
            NavigationStack {
                Form {
                    Section(StaticContent.FollowupPreview.yourName) {
                        TextField(StaticContent.FollowupPreview.namePlaceholder, text: $tempName)
                    }
                }
                .navigationTitle(StaticContent.FollowupPreview.yourName)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(StaticContent.FollowupPreview.saveButton) {
                            saveName()
                        }
                        .disabled(tempName.isEmpty)
                    }
                }
            }
        }
    }

    private var generatedMessage: String {
        """
        Hi \(invoice.clientName),

        I hope you're doing well.

        I wanted to follow up regarding the invoice of \(invoice.formattedAmount), which was due on \(invoice.dueDate.formatted(date: .long, time: .omitted)).

        As of today, it appears that the payment has not yet been received. Kindly let me know if there are any issues or if you need any clarification.

        I would appreciate it if you could arrange the payment at your earliest convenience.

        Thank you,
        \(senderName.isEmpty ? StaticContent.FollowupPreview.yourName : senderName)
        """
    }
}
