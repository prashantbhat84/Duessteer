////
////  AppConfig.swift
////  Duesteer
////
////  Created by Prashant Bhat on 14/06/26.
////
//
//import Foundation
//import Supabase
//
//struct AppConfig: Decodable {
//    let privacyPolicyURL: String
//    let termsURL: String
//    let supportEmail: String
//}
//
//enum AppConfigService {
//    struct AppSettingsRow: Decodable {
//        let privacy_policy_url: String
//        let terms_url: String
//        let support_email: String
//    }
//
//    static func fetch() async throws -> AppConfig {
//        // Fetch rows from the "app_settings" table
//        let response = try await SupabaseManager.shared.client
//            .from("app_config")
//            .select()
//            .limit(1)
//            .execute()
//        // Decode the response data into our intermediate row type
//        let data = response.data
//        let rows = try JSONDecoder().decode([AppSettingsRow].self, from: data)
//        guard let row = rows.first else {
//            throw NSError(domain: "AppConfigService", code: 404, userInfo: [NSLocalizedDescriptionKey: "No app settings found."])
//        }
//
//        // Map to our AppConfig model
//        return AppConfig(
//            privacyPolicyURL: row.privacy_policy_url,
//            termsURL: row.terms_url,
//            supportEmail: row.support_email
//        )
//    }
//}
//
