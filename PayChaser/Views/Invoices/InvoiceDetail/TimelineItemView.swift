//
//  TimelineItemView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 19/03/26.
//
import SwiftUI

struct TimelineItemView: View {
    
    let event: EscalationEvent
    let isLatest:Bool

//    var body: some View {
//        VStack(alignment: .leading, spacing: 8) {
//            
//            HStack {
//                Text(title(for: event)) // 👈 HERE
//                    .font(.headline)
//                
//                Spacer()
//                
//                if event.type == .escalation {
//                    Text(statusText(for: event))
//                        .font(.caption)
//                        .foregroundColor(.green)
//                }
//            }
//            
//            Text(event.sentAt.formatted(date: .abbreviated, time: .shortened))
//                .font(.caption)
//                .foregroundStyle(.secondary)
//            
////            if let preview = event.messagePreview {
////                Text(preview)
////                    .lineLimit(3)
////            }
//        }
//        .padding()
////        .background(Color(.systemGray6))
////        .cornerRadius(12)
//    }
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            
            // MARK: - Dot
            Circle()
                .fill(isLatest ? Color.black : Color.gray.opacity(0.4))
                .frame(width: 8, height: 8)
                .padding(.top, 6)
            
            VStack(alignment: .leading, spacing: 8) {
                
                HStack {
                    Text(title(for: event))
                        .font(.headline)
                    
                    Spacer()
                    
                    if event.type == .escalation {
                        Text(statusText(for: event))
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
                
                Text(event.sentAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
    
    // 👇 KEEP IT HERE
    private func title(for event: EscalationEvent) -> String {
        switch event.type {
        case .escalation:
            return event.stage?.displayName ?? ""
            
        case .paid:
            return "Marked as Paid"
            
        case .archived:
            return "Archived"
        case .created:
            return "Invoice Created"
        case .edited:
            return "Invoice Edited"
        }
        
        
    }
    func statusText(for event: EscalationEvent) -> String {
        switch event.type {
        case .escalation:
            return "Sent"
        case .paid:
            return "Completed"
        case .archived:
            return "Archived"
        case .created:
             return "Created"
        case .edited:
            return "Edited"
        }
    }
}
