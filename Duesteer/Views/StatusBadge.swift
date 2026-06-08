//
//  StatusBadge.swift
//  PayChaser
//
//  Created by Prashant Bhat on 20/04/26.
//

import SwiftUI

struct StatusBadge: View {
    let title: String
    let color: Color

    var body: some View {
        Text(title)
            .font(.system(.caption2, weight: .bold))  // Consistent font weight/size
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .cornerRadius(6)
    }
}
