//
//  APIResponses.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import Foundation

struct AuthResponse: Codable {
    let user: User
    let token: String
}

struct DailyWordResponse: Codable {
    let vocabulary: Vocabulary
    let progress: UserProgress
}

struct PlacementTestQuestion: Codable, Identifiable {
    let id: String
    let question: String
    let options: [String]
    let difficulty: String
}

struct PlacementTestSubmission: Codable {
    let answers: [String: String]  // questionID: selectedAnswer
}

struct PlacementTestResult: Codable {
    let score: Int
    let totalQuestions: Int
    let assignedLevel: String
    let breakdown: [String: Int]

    enum CodingKeys: String, CodingKey {
        case score
        case totalQuestions = "total_questions"
        case assignedLevel = "assigned_level"
        case breakdown
    }
}
