//
//  NotificationTestView.swift
//  PayChaser
//
//  Created by Prashant Bhat on 10/05/26.
//


import SwiftUI

struct NotificationView: View {

    var body: some View {

        VStack(spacing: 20) {

            Button("Request Permission") {
                NotificationManager.shared.requestPermission()
            }

            Button("Schedule 1 Minute Notification") {
                NotificationManager.shared
                    .scheduleTestNotification()
            }
        }
        .padding()
    }
}
