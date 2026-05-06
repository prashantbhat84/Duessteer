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
    var createdAt: Date
    var updatedAt: Date

    init(
        id: String = "primary",
        senderName: String = ""
    ) {
        self.id = id
        self.senderName = senderName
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

            print("RESULT COUNT:", results.count)

            results.forEach {
                print("ID:", $0.id)
                print("NAME:", $0.senderName)
            }
            print(results.first)
            return results.first

        } catch {

            print("FETCH ERROR:", error)
            return nil
        }
    }
    

    func getOrCreate(
        context: ModelContext
    ) -> UserSettings {

        if let existing = fetch(context: context) {
            return existing
        }

        let settings = UserSettings()

        context.insert(settings)

        do {
            try context.save()
            return settings
        } catch {
            fatalError(
                "Failed creating UserSettings: \(error)"
            )
        }
    }

    func updateSenderName(
        _ name: String,
        context: ModelContext
    ) throws {

        let settings = getOrCreate(
            context: context
        )
        print("Before",settings.senderName)
        settings.senderName = name
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
    
        settings.updatedAt = Date()
        print("After",settings.senderName)
        try context.save()
        print("Save success")
    }
}
