//
//  SetupView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 16/02/26.
//

import SwiftUI
import SwiftData

struct SetupView: View {
    
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var context
    
    @State private var senderName: String = ""
    @Query private var settings: [AppSettings] 
    
    var body: some View {
        VStack(spacing: 24) {
            
            Text("Welcome to PayChaser")
                .font(.largeTitle)
                .bold()
            
            Text("Enter your name as it should appear in reminders.")
                .foregroundStyle(.secondary)
            
            TextField("Your Name", text: $senderName)
                .textFieldStyle(.roundedBorder)
            
            Button("Continue") {
                saveAndProceed()
            }
            .buttonStyle(.borderedProminent)
            .disabled(senderName.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding()
    }
    func saveAndProceed() {
        if let existing = settings.first {
            existing.senderName = senderName
        } else {
            let newSettings = AppSettings(senderName: senderName)
            context.insert(newSettings)
        }
        
        try? context.save()
        
        appState.route = .invoices
    }
}
    
    

