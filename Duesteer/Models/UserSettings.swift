//
//  UserSettings.swift
//  PayChaser
//
//  Created by Prashant Bhat on 12/02/26.
//

import Foundation
import SwiftData

@Model
final class UserSettings {

    @Attribute(.unique)
    var id: String

    var senderName: String
    var email: String
    var isPremium: Bool

    var createdAt: Date
    var updatedAt: Date
    

    init(
        id: String = "primary",
        senderName: String = "",
        email: String = "",
        isPremium: Bool = false
    ) {
        self.id = id
        self.senderName = senderName
        self.email = email
        self.isPremium = isPremium
        self.createdAt = Date()
        self.updatedAt = Date()
       
    }
}



@MainActor
final class UserSettingsStore {

    static let shared = UserSettingsStore()

    private init() {}

    func fetch(
        context: ModelContext
    ) -> UserSettings? {

        let descriptor = FetchDescriptor<UserSettings>()

        do {

            let results = try context.fetch(descriptor)

            return results.first

        } catch {

            print("FETCH ERROR:", error)
            return nil
        }
    }
    

    func getOrCreate(
        context: ModelContext
    ) -> UserSettings? {

        if let existing = fetch(context: context) {
            return existing
        }

        let settings = UserSettings()

        context.insert(settings)

        do {
            try context.save()
            return settings
        } catch {
            // log to post hog.
            print("Error saving settings: \(error)")
            return nil
        }
    }

    func updateSenderName(
        _ name: String,
        context: ModelContext
    ) throws {

        guard let settings = getOrCreate(context: context) else { return }
        
        settings.senderName = name
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
    
        settings.updatedAt = Date()
        try context.save()
       
    }

}

