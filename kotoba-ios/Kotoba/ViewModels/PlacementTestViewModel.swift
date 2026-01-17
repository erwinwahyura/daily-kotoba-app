//
//  PlacementTestViewModel.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import Foundation

@MainActor
class PlacementTestViewModel: ObservableObject {
    @Published var questions: [PlacementTestQuestion] = []
    @Published var currentQuestionIndex = 0
    @Published var selectedAnswers: [String: String] = [:]  // questionID: answer
    @Published var isLoading = false
    @Published var testResult: PlacementTestResult?
    @Published var errorMessage: String?

    func loadQuestions() async {
        isLoading = true

        do {
            let response: [String: [PlacementTestQuestion]] = try await APIService.shared.request(
                endpoint: APIConstants.placementTest,
                requiresAuth: true
            )
            questions = response["questions"] ?? []
        } catch {
            errorMessage = "Failed to load questions: \(error.localizedDescription)"
        }

        isLoading = false
    }

    func selectAnswer(questionID: String, answer: String) {
        selectedAnswers[questionID] = answer
    }

    func submitTest() async {
        isLoading = true

        do {
            let submission = PlacementTestSubmission(answers: selectedAnswers)
            let bodyData = try JSONEncoder().encode(submission)

            testResult = try await APIService.shared.request(
                endpoint: APIConstants.placementTestSubmit,
                method: "POST",
                body: bodyData,
                requiresAuth: true
            )
        } catch {
            errorMessage = "Failed to submit test: \(error.localizedDescription)"
        }

        isLoading = false
    }

    var currentQuestion: PlacementTestQuestion? {
        guard currentQuestionIndex < questions.count else { return nil }
        return questions[currentQuestionIndex]
    }

    var progress: Double {
        guard !questions.isEmpty else { return 0 }
        return Double(selectedAnswers.count) / Double(questions.count)
    }
}
