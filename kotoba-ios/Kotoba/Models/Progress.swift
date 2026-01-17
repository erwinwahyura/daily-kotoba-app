//
//  Progress.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import Foundation

struct UserProgress: Codable {
    let currentVocabIndex: Int
    let currentLevel: String
    let streakDays: Int
    let lastStudyDate: Date?
    let wordsLearned: Int
    let wordsSkipped: Int
    let totalWordsInLevel: Int

    enum CodingKeys: String, CodingKey {
        case currentVocabIndex = "current_vocab_index"
        case currentLevel = "current_level"
        case streakDays = "streak_days"
        case lastStudyDate = "last_study_date"
        case wordsLearned = "words_learned"
        case wordsSkipped = "words_skipped"
        case totalWordsInLevel = "total_words_in_level"
    }
}
