//
//  AppConfigViewModel.swift
//  Duesteer
//
//  Created by Prashant Bhat on 14/06/26.
//

import Observation


@MainActor
@Observable
final class AppConfigViewModel {

    var privacyPolicyURL: String = ""
    var termsURL: String = ""
    var supportEmail: String = ""

    func load(_ privacyURL:String, _ terms: String, _ supportEmail: String) {
        self.privacyPolicyURL = privacyURL
        self.termsURL = terms
        self.supportEmail = supportEmail
    }
}
