//
//  VocabularyViewModel.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import Foundation
import WidgetKit

@MainActor
class VocabularyViewModel: ObservableObject {
    @Published var currentVocab: Vocabulary?
    @Published var progress: UserProgress?
    @Published var isLoading = false
    @Published var errorMessage: String?

    func loadDailyWord() async {
        isLoading = true

        do {
            let response: DailyWordResponse = try await APIService.shared.request(
                endpoint: APIConstants.vocabDaily,
                requiresAuth: true
            )
            currentVocab = response.vocabulary
            progress = response.progress

            // Save to UserDefaults for widget
            saveVocabForWidget(response.vocabulary)
        } catch {
            errorMessage = "Failed to load word: \(error.localizedDescription)"
        }

        isLoading = false
    }

    func skipWord() async {
        guard let vocab = currentVocab else { return }
        isLoading = true

        do {
            let endpoint = String(format: APIConstants.vocabSkip, vocab.id)
            let response: DailyWordResponse = try await APIService.shared.request(
                endpoint: endpoint,
                method: "POST",
                requiresAuth: true
            )
            currentVocab = response.vocabulary
            progress = response.progress

            // Update widget
            saveVocabForWidget(response.vocabulary)
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            errorMessage = "Failed to skip word: \(error.localizedDescription)"
        }

        isLoading = false
    }

    private func saveVocabForWidget(_ vocab: Vocabulary) {
        let defaults = UserDefaults(suiteName: AppGroupConstants.groupIdentifier)

        if let encoded = try? JSONEncoder().encode(vocab) {
            defaults?.set(encoded, forKey: AppGroupConstants.widgetVocabKey)
        }
    }
}
