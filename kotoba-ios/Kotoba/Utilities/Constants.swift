//
//  Constants.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import Foundation

struct APIConstants {
    #if DEBUG
    static let baseURL = "http://localhost:8080/api"
    #else
    static let baseURL = "https://your-production-api.com/api"
    #endif

    static let authRegister = "/auth/register"
    static let authLogin = "/auth/login"
    static let authMe = "/auth/me"
    static let vocabDaily = "/vocab/daily"
    static let vocabSkip = "/vocab/%@/skip"  // %@ will be replaced with vocab ID
    static let progress = "/progress"
    static let placementTest = "/placement-test"
    static let placementTestSubmit = "/placement-test/submit"
}

struct AppGroupConstants {
    static let groupIdentifier = "group.com.erwin.kotoba"
    static let widgetVocabKey = "widget_current_vocab"
}
