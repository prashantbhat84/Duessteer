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
    let freeQuotaExhausted: Bool

    enum CodingKeys: String, CodingKey {
        case email
        case name
        case isPremium = "is_premium"
        case freeQuotaExhausted = "free_quota_exhausted"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        email = try container.decode(String.self, forKey: .email)
        name = try container.decode(String.self, forKey: .name)
        isPremium = try container.decode(Bool.self, forKey: .isPremium)
        // Default to false so rows created before the column existed still decode.
        freeQuotaExhausted =
            try container.decodeIfPresent(
                Bool.self,
                forKey: .freeQuotaExhausted
            )
            ?? false
    }
}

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
    let freeInvoiceLimit: String

    let monthlyPriceDisplay: String
    let monthlyPriceAmount: String
    let yearlyPriceDisplay: String
    let yearlyPriceAmount: String
    let yearlyMonthlyEquivalent: String
    let newClientCoolDown: Int
    let paysOnTimeClientCoolDown: Int
    let paysLateClientCoolDown: Int
    let hardToReachClientCoolDown: Int
    let formalDemandDeadlineDays: Int
}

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
                string: StaticContent.Supabase.projectURLString
            )!,
            supabaseKey: StaticContent.Supabase.publishableKey
        )
    }

    private struct DeleteUserRequest: Encodable {
        let email: String
    }

    private struct DeleteUserResponse: Decodable {
        let success: Bool
    }
    private struct UpdateFreeQuotaRequest: Encodable {
        let email: String
    }

    private struct UpdateFreeQuotaResponse: Decodable {
        let success: Bool
    }
    private struct FetchFreeQuotaRequest: Encodable {
        let email: String
    }

    private struct FetchFreeQuotaResponse: Decodable {
        let freeQuotaExhausted: Bool

        enum CodingKeys: String, CodingKey {
            case freeQuotaExhausted = "free_quota_exhausted"
        }
    }
    private struct RefreshSubscriptionStatusRequest: Encodable {
        let email: String
    }

    private struct RefreshSubscriptionStatusResponse: Decodable {
        let isPremium: Bool

        enum CodingKeys: String, CodingKey {
            case isPremium = "is_premium"
        }
    }
    func deleteUserAccount(email: String) async throws -> Bool {
        let request = DeleteUserRequest(
            email: email
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased()
        )

        do {
            let response: DeleteUserResponse =
                try await client.functions.invoke(
                    "deleteUserAccount",
                    options: FunctionInvokeOptions(
                        body: request
                    )
                )

            return response.success
        } catch {
            return false
        }
    }
    func createOrUpdateUser(
        email: String,
        name: String
    ) async throws -> UserResponse {
        let request = UserDTO(
                email: email
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .lowercased(),
                name: name
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            )

            let user: UserResponse = try await client.functions.invoke(
                "createOrUpdateUser",
                options: FunctionInvokeOptions(
                    body: request
                )
            )

            return user
    }
    func refreshSubscriptionStatus(
        email: String
    ) async throws -> Bool {
        let request = RefreshSubscriptionStatusRequest(
            email: email
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased()
        )

        let response: RefreshSubscriptionStatusResponse =
            try await client.functions.invoke(
                "updateSubscriptionStatus",
                options: FunctionInvokeOptions(
                    body: request
                )
            )

        return response.isPremium
    }
    func fetchFreeQuotaExhausted(
        email: String
    ) async throws -> Bool {
        let request = FetchFreeQuotaRequest(
            email: email
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased()
        )

        let response: FetchFreeQuotaResponse =
            try await client.functions.invoke(
                "fetchFreeQuotaExhausted",
                options: FunctionInvokeOptions(
                    body: request
                )
            )

        return response.freeQuotaExhausted
    }
    func updateFreeQuotaExhausted(
        email: String
    ) async throws {
        let request = UpdateFreeQuotaRequest(
            email: email
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased()
        )

        let response: UpdateFreeQuotaResponse =
            try await client.functions.invoke(
                "updateFreeQuotaExhausted",
                options: FunctionInvokeOptions(
                    body: request
                )
            )

        guard response.success else {
            throw URLError(.cannotParseResponse)
        }
    }

    func getConfig() async throws -> AppConfig {
        let response =
            try await client
            .from(StaticContent.Supabase.appConfigTable)
            .select()
            .execute()

        let data = response.data
        let rows = try JSONDecoder().decode([AppConfigRow].self, from: data)

        let configMap = Dictionary(
            uniqueKeysWithValues: rows.map { ($0.key, $0.value) }
        )

        return AppConfig(
            privacyPolicyURL: configMap[
                StaticContent.Supabase.privacyPolicyURLKey
            ] ?? "",
            termsURL: configMap[StaticContent.Supabase.termsURLKey] ?? "",
            supportEmail: configMap[StaticContent.Supabase.supportEmailKey]
                ?? "",

            paywallHeadline: configMap[
                StaticContent.Supabase.paywallHeadlineKey
            ] ?? "",
            paywallSubheadline: configMap[
                StaticContent.Supabase.paywallSubheadlineKey
            ] ?? "",
            recommendedPlan: configMap[
                StaticContent.Supabase.recommendedPlanKey
            ] ?? StaticContent.AppConfigDefaults.recommendedPlan,
            yearlyBadgeText: configMap[
                StaticContent.Supabase.yearlyBadgeTextKey
            ] ?? "",

            monthlyProductId: configMap[
                StaticContent.Supabase.monthlyProductIdKey
            ] ?? "",
            yearlyProductId: configMap[
                StaticContent.Supabase.yearlyProductIdKey
            ] ?? "",
            freeInvoiceLimit: configMap[
                StaticContent.Supabase.freeInvoiceLimitKey
            ] ?? StaticContent.Supabase.freeInvoiceLimitDefault,

            monthlyPriceDisplay: configMap[
                StaticContent.Supabase.monthlyPriceDisplayKey
            ] ?? StaticContent.AppConfigDefaults.monthlyPriceDisplay,
            monthlyPriceAmount: configMap[
                StaticContent.Supabase.monthlyPriceAmountKey
            ] ?? StaticContent.AppConfigDefaults.monthlyPriceAmount,
            yearlyPriceDisplay: configMap[
                StaticContent.Supabase.yearlyPriceDisplayKey
            ] ?? StaticContent.AppConfigDefaults.yearlyPriceDisplay,
            yearlyPriceAmount: configMap[
                StaticContent.Supabase.yearlyPriceAmountKey
            ] ?? StaticContent.AppConfigDefaults.yearlyPriceAmount,
            yearlyMonthlyEquivalent: configMap[
                StaticContent.Supabase.yearlyMonthlyEquivalentKey
            ] ?? StaticContent.AppConfigDefaults.yearlyMonthlyEquivalent,

            newClientCoolDown: Int(
                configMap[StaticContent.Supabase.newClientCoolDownKey] ?? ""
            ) ?? 0,
            paysOnTimeClientCoolDown: Int(
                configMap[StaticContent.Supabase.paysOnTimeClientCoolDownKey]
                    ?? ""
            ) ?? 0,
            paysLateClientCoolDown: Int(
                configMap[StaticContent.Supabase.paysLateClientCoolDownKey]
                    ?? ""
            ) ?? 0,
            hardToReachClientCoolDown: Int(
                configMap[StaticContent.Supabase.hardToReachClientCoolDownKey]
                    ?? ""
            ) ?? 0,
            formalDemandDeadlineDays: Int(
                configMap[StaticContent.Supabase.formalDemandDeadlineDaysKey]
                    ?? ""
            ) ?? StaticContent.Supabase.formalDemandDeadlineDaysDefault
        )
    }
}
