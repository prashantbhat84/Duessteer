//
//  TimeConfig.swift
//  PayChaser
//
//  Created by Prashant Bhat on 25/04/26.
//


enum TimeConfig {
    #if DEBUG
    static let isDebug = true
    #else
    static let isDebug = false
    #endif
}