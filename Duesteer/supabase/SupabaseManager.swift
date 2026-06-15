//
//  SupabaseManager.swift
//  Duesteer
//
//  Created by Prashant Bhat on 11/06/26.
//

import Foundation
import Supabase

struct UserDTO: Codable {
    let email: String
    let name: String
}

struct UserResponse: Codable {

    let email: String
    let name: String
    let isPremium: Bool

    enum CodingKeys: String, CodingKey {
        case email
        case name
        case isPremium = "is_premium"
    }
}
//struct AppConfig: Decodable {
//    let privacyPolicyURL: String
//    let termsURL: String
//    let supportEmail: String
//}
struct AppConfig: Decodable {
    let privacyPolicyURL: String
    let termsURL: String
    let supportEmail: String

    let paywallHeadline: String
    let paywallSubheadline: String
    let recommendedPlan: String
    let yearlyBadgeText: String

    let monthlyProductId: String
    let yearlyProductId: String
}

//struct AppSettingsRow: Decodable {
//    let privacy_policy_url: String
//    let terms_url: String
//    let support_email: String
//}

private struct AppConfigRow: Decodable {
    let key: String
    let value: String
    let updated_at: String?
}

final class SupabaseManager {

    static let shared = SupabaseManager()

    let client: SupabaseClient

    private init() {
        client = SupabaseClient(
            supabaseURL: URL(
                string: "https://qumeqexsmtitkfuplhtn.supabase.co"
            )!,
            supabaseKey: "sb_publishable_5HpQYAZlfaX7WACiqv18ag_9GXc5xo0"
        )
    }
    func createOrUpdateUser(
        email: String,
        name: String
    ) async throws -> UserResponse {

        let user = UserDTO(
            email: email,
            name: name
        )

        let response =
            try await client
            .from("users")
            .upsert(
                user,
                onConflict: "email"
            )
            .select()
            .single()
            .execute()

        return try JSONDecoder()
            .decode(
                UserResponse.self,
                from: response.data
            )
    }
    func refreshSubscriptionStatus(email: String) async throws -> Bool {
        // Fetch the user row matching the email and return premium status
        let response = try await client
            .from("users")
            .select()
            .eq("email", value: email)
            .single()
            .execute()

        let user = try JSONDecoder().decode(UserResponse.self, from: response.data)
        return user.isPremium
    }
    func getConfig() async throws -> AppConfig {

        let response =
            try await client
            .from("app_config")
            .select()
            .execute()

        let data = response.data
        let rows = try JSONDecoder().decode([AppConfigRow].self, from: data)

        let configMap = Dictionary(
            uniqueKeysWithValues: rows.map { ($0.key, $0.value) }
        )

//        return AppConfig(
//            privacyPolicyURL: configMap["privacy_policy_url"] ?? "",
//            termsURL: configMap["terms_url"] ?? "",
//            supportEmail: configMap["support_email"] ?? ""
//        )
        return AppConfig(
            privacyPolicyURL: configMap["privacy_policy_url"] ?? "",
            termsURL: configMap["terms_url"] ?? "",
            supportEmail: configMap["support_email"] ?? "",

            paywallHeadline: configMap["paywall_headline"] ?? "",
            paywallSubheadline: configMap["paywall_subheadline"] ?? "",
            recommendedPlan: configMap["recommended_plan"] ?? "yearly",
            yearlyBadgeText: configMap["yearly_badge_text"] ?? "",

            monthlyProductId: configMap["monthly_product_id"] ?? "",
            yearlyProductId: configMap["yearly_product_id"] ?? ""
        )
    }

}
