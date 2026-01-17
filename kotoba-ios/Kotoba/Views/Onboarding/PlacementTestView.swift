//
//  PlacementTestView.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import SwiftUI

struct PlacementTestView: View {
    @StateObject private var vm = PlacementTestViewModel()
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showResult = false

    var body: some View {
        VStack {
            if vm.isLoading {
                ProgressView("Loading...")
            } else if let result = vm.testResult {
                TestResultView(result: result)
            } else if let question = vm.currentQuestion {
                QuestionView(
                    question: question,
                    selectedAnswer: vm.selectedAnswers[question.id],
                    onSelectAnswer: { answer in
                        vm.selectAnswer(questionID: question.id, answer: answer)
                    }
                )

                HStack {
                    if vm.currentQuestionIndex > 0 {
                        Button("Previous") {
                            vm.currentQuestionIndex -= 1
                        }
                    }

                    Spacer()

                    if vm.currentQuestionIndex < vm.questions.count - 1 {
                        Button("Next") {
                            vm.currentQuestionIndex += 1
                        }
                        .disabled(vm.selectedAnswers[question.id] == nil)
                    } else {
                        Button("Submit") {
                            Task {
                                await vm.submitTest()
                            }
                        }
                        .disabled(vm.selectedAnswers.count != vm.questions.count)
                    }
                }
                .padding()
            }
        }
        .task {
            await vm.loadQuestions()
        }
    }
}

struct QuestionView: View {
    let question: PlacementTestQuestion
    let selectedAnswer: String?
    let onSelectAnswer: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(question.question)
                .font(.headline)

            ForEach(question.options, id: \.self) { option in
                Button(action: {
                    onSelectAnswer(option)
                }) {
                    HStack {
                        Text(option)
                        Spacer()
                        if selectedAnswer == option {
                            Image(systemName: "checkmark.circle.fill")
                        }
                    }
                    .padding()
                    .background(selectedAnswer == option ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
                    .cornerRadius(10)
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
    }
}

struct TestResultView: View {
    let result: PlacementTestResult

    var body: some View {
        VStack(spacing: 20) {
            Text("Test Complete!")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Your Level: \(result.assignedLevel)")
                .font(.title)

            Text("Score: \(result.score)/\(result.totalQuestions)")
                .font(.title2)

            Spacer()
        }
        .padding()
    }
}
