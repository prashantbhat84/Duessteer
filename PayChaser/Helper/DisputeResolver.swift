//
//  DisputeResolver.swift
//  PayChaser
//
//  Created by Prashant Bhat on 25/04/26.
//

import Foundation


enum DisputeResolver  {
    case paid(date: Date) 
    case promised(date:Date)
    case declined
}
