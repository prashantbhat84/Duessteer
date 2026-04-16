//
//  InvoiceInfoBanner.swift
//  PayChaser
//
//  Created by Prashant Bhat on 16/04/26.
//


import SwiftUI

struct InvoiceInfoBanner: View {
    let systemImage: String
    let message: Text // Using Text allows for the multi-color concatenation we discussed
    let tintColor: Color
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(tintColor)
                .padding(.top, 2)
            
            message
                .font(.subheadline)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer(minLength: 0)
        }
        .padding()
        .background(tintColor.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(tintColor.opacity(0.2), lineWidth: 1)
        )
        .padding(.horizontal)
    }
}
