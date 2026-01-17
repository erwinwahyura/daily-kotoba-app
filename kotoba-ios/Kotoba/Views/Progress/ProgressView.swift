//
//  ProgressView.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import SwiftUI

struct KotobaProgressView: View {
    @StateObject private var vm = ProgressViewModel()

    var body: some View {
        NavigationView {
            ScrollView {
                if vm.isLoading {
                    ProgressView()
                } else if let progress = vm.progress {
                    VStack(spacing: 25) {
                        // Streak card
                        StatCard(
                            title: "Current Streak",
                            value: "\(progress.streakDays)",
                            subtitle: "days",
                            icon: "flame.fill",
                            color: .orange
                        )

                        // Words learned
                        StatCard(
                            title: "Words Learned",
                            value: "\(progress.wordsLearned)",
                            subtitle: "total",
                            icon: "book.fill",
                            color: .blue
                        )

                        // Current level
                        StatCard(
                            title: "Current Level",
                            value: progress.currentLevel,
                            subtitle: "JLPT",
                            icon: "star.fill",
                            color: .green
                        )

                        // Progress in level
                        VStack(alignment: .leading) {
                            Text("Level Progress")
                                .font(.headline)

                            Text("\(progress.currentVocabIndex)/\(progress.totalWordsInLevel) words")
                                .font(.caption)
                                .foregroundColor(.secondary)

                            ProgressView(value: Double(progress.currentVocabIndex), total: Double(progress.totalWordsInLevel))
                                .tint(.blue)
                        }
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(15)
                    }
                    .padding()
                }
            }
            .navigationTitle("Progress")
            .task {
                await vm.loadProgress()
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundColor(color)

            Spacer()

            VStack(alignment: .trailing) {
                Text(value)
                    .font(.title)
                    .fontWeight(.bold)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(15)
    }
}
