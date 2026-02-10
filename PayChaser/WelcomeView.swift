//
//  ContentView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 08/02/26.
//

import SwiftUI
import AuthenticationServices

struct WelcomeView: View {
    
    @EnvironmentObject var appState: AppState
    var body: some View {
        VStack(spacing: 30) {

            ZStack {
                Circle()
                    .fill(Color.blue)
                    .frame(width: 100, height: 100)

                Image(systemName: "checkmark")
                    .font(.system(size: 90, weight: .bold))
                    .foregroundColor(.white)
               
            }
           
            Rectangle()
            .fill(Color.white)
            .frame(height: 14)
            .offset(y: -21)

            Text("Resolve overdue invoices faster")
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)

            Text("Generate professional follow-ups without awkward emails")
                .foregroundStyle(.secondary .opacity(0.99))
                .multilineTextAlignment(.center)
            
            VStack(spacing: 6){
                SignInWithAppleButton(
                    onRequest: { _ in },
                    onCompletion: { _ in }
                )
                .frame(height: 70)
                .clipShape(RoundedRectangle(cornerRadius: 35))
                
                Button {
                    // guest mode entry (wire later)
                    appState.route = .invoices
                    
                } label: {
                    Text("Try without account")
                        .font(.system(size: 27))
                        
                        .foregroundColor(.blue)
                        .underline()
                }
                .padding(.top, 8)
            }

            

        }
        .padding()
    }
}

#Preview {
    WelcomeView()
        .environmentObject(AppState())
}

