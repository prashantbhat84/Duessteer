//
//  Appsettings.swift
//  PayChaser
//
//  Created by Prashant Bhat on 16/02/26.
//

import SwiftData

@Model
class AppSettings {
    var senderName: String
    
    init(senderName: String = "") {
        self.senderName = senderName
    }
}
