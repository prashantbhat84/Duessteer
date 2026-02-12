//
//  UserSettings.swift
//  PayChaser
//
//  Created by Prashant Bhat on 12/02/26.
//

import SwiftData

@Model
final class UserSettings {
    var senderName: String

    init(senderName: String = "") {
        self.senderName = senderName
    }
}


