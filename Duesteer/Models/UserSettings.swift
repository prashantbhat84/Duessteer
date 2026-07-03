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
        id: String = StaticContent.UserSettings.defaultID,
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

            AnalyticsManager.shared.logError(
                StaticContent.UserSettings.fetchErrorMessage(error: error),
                screen: .settings,
                attributes: [
                    StaticContent.InvoiceList.emailLabel: UserDefaults.standard.string(
                        forKey: StaticContent.InvoiceList.userEmailDefaultsKey
                    ) ?? ""
                ]
            )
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
            AnalyticsManager.shared.logError(
                StaticContent.UserSettings.saveErrorMessage(error: error),
                screen: .settings,
                attributes: [
                    StaticContent.InvoiceList.emailLabel: UserDefaults.standard.string(
                        forKey: StaticContent.InvoiceList.userEmailDefaultsKey
                    ) ?? ""
                ]
            )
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

