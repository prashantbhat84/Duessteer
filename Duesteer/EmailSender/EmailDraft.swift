//
//  EmailDraft.swift
//  PayChaser
//
//  Created by Prashant Bhat on 08/05/26.
//


// EmailDraft.swift

import Foundation

struct EmailDraft: Identifiable, Hashable {
    let id = UUID()

    let recipient: String
    let subject: String
    let body: String
    var isHTML: Bool = false
}