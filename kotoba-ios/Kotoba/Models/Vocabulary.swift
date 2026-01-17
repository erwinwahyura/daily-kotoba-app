//
//  Vocabulary.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import Foundation

struct Vocabulary: Codable, Identifiable {
    let id: String
    let word: String
    let reading: String
    let shortMeaning: String
    let detailedExplanation: String
    let exampleSentences: [String]
    let usageNotes: String?
    let jlptLevel: String
    let indexPosition: Int
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, word, reading
        case shortMeaning = "short_meaning"
        case detailedExplanation = "detailed_explanation"
        case exampleSentences = "example_sentences"
        case usageNotes = "usage_notes"
        case jlptLevel = "jlpt_level"
        case indexPosition = "index_position"
        case createdAt = "created_at"
    }
}
