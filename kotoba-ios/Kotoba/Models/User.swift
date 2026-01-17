//
//  User.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import Foundation

struct User: Codable, Identifiable {
    let id: String
    let email: String
    var currentJLPTLevel: String
    let createdAt: Date
    let updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id, email
        case currentJLPTLevel = "current_jlpt_level"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
