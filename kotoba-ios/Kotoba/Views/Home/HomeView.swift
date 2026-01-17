//
//  HomeView.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import SwiftUI

struct HomeView: View {
    @StateObject private var vm = VocabularyViewModel()
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        NavigationView {
            VStack {
                if vm.isLoading {
                    ProgressView()
                } else if let vocab = vm.currentVocab {
                    VStack(spacing: 30) {
                        // Progress indicator
                        if let progress = vm.progress {
                            ProgressBar(progress: progress)
                        }

                        // Vocabulary card
                        VocabularyCard(vocab: vocab)

                        // Action buttons
                        HStack(spacing: 20) {
                            NavigationLink(destination: WordDetailView(vocab: vocab)) {
                                Text("View Details")
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }

                            Button(action: {
                                Task {
                                    await vm.skipWord()
                                }
                            }) {
                                Text("I Know This")
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Color.green)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                        }

                        Spacer()
                    }
                    .padding()
                } else {
                    Text("No vocabulary available")
                }
            }
            .navigationTitle("Today's Word")
            .task {
                await vm.loadDailyWord()
            }
        }
    }
}

struct VocabularyCard: View {
    let vocab: Vocabulary

    var body: some View {
        VStack(spacing: 15) {
            Text(vocab.word)
                .font(.system(size: 48))
                .fontWeight(.bold)

            Text(vocab.reading)
                .font(.title2)
                .foregroundColor(.secondary)

            Text(vocab.shortMeaning)
                .font(.title3)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.blue.opacity(0.1))
        .cornerRadius(15)
    }
}

struct ProgressBar: View {
    let progress: UserProgress

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Day \(progress.currentVocabIndex + 1)/\(progress.totalWordsInLevel)")
                Spacer()
                Text(progress.currentLevel)
                    .fontWeight(.bold)
            }
            .font(.caption)

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 8)
                        .cornerRadius(4)

                    Rectangle()
                        .fill(Color.blue)
                        .frame(width: geometry.size.width * progressPercentage, height: 8)
                        .cornerRadius(4)
                }
            }
            .frame(height: 8)

            HStack {
                Text("🔥 \(progress.streakDays) day streak")
                Spacer()
                Text("\(progress.wordsLearned) words learned")
            }
            .font(.caption2)
            .foregroundColor(.secondary)
        }
    }

    private var progressPercentage: CGFloat {
        CGFloat(progress.currentVocabIndex) / CGFloat(progress.totalWordsInLevel)
    }
}
