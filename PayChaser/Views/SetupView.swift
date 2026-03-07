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
        VStack(spacing: 32) {
            
            Spacer()
            
            // MARK: - Brand Logo Placeholder
            
            VStack(spacing: 8) {
                Image(systemName: "arrow.up.right.circle.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 48, height: 48)
                            .foregroundStyle(.black)
                
                Text(StaticContent.title)
                    .font(.title2)
                    .fontWeight(.semibold)
            }
            
            Spacer()
            
            // MARK: - Headline
            
            VStack(spacing: 12) {
                Text(StaticContent.mainMessage)
                    .font(.system(size: 30, weight: .bold))
                    .multilineTextAlignment(.center)
                           
                Text(StaticContent.secondaryMessage)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
              
            }
            
            // MARK: - Input
            
            VStack(spacing: 16) {
                TextField(StaticContent.placeHolderContent, text: $senderName)
                    .textFieldStyle(.roundedBorder)
                
                Button(StaticContent.continueButton) {
                    saveAndProceed()
                }
                .buttonStyle(.borderedProminent)
                .disabled(senderName.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            
            Spacer()
        }
        .padding()
    
    
//    var body: some View {
//        VStack(spacing: 32) {
//            Spacer()
//            VStack(spacing: 8){
//                
//            }
//            
//            Text("Take Control of Overdue Payments")
//                .font(.largeTitle)
//                .bold()
//            
//            Text("Enter your name as it should appear in escalation emails.")
//                .foregroundStyle(.secondary)
//            Text("Your escalation system starts here.")
//                .foregroundStyle(.primary)
//            
//            TextField("Your Name", text: $senderName)
//                .textFieldStyle(.roundedBorder)
//            
//            Button("Continue") {
//                saveAndProceed()
//            }
//            .buttonStyle(.borderedProminent)
//            .disabled(senderName.trimmingCharacters(in: .whitespaces).isEmpty)
        }
//        .padding()
//    }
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
    
    

