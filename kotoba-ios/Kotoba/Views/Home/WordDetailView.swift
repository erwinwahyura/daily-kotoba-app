//
//  WordDetailView.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import SwiftUI

struct WordDetailView: View {
    let vocab: Vocabulary

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 25) {
                // Main word
                VStack(spacing: 10) {
                    Text(vocab.word)
                        .font(.system(size: 56))
                        .fontWeight(.bold)

                    Text(vocab.reading)
                        .font(.title)
                        .foregroundColor(.secondary)

                    Text(vocab.shortMeaning)
                        .font(.title2)
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 20)

                Divider()

                // Detailed explanation
                VStack(alignment: .leading, spacing: 10) {
                    Text("Explanation")
                        .font(.headline)

                    Text(vocab.detailedExplanation)
                        .font(.body)
                }

                Divider()

                // Example sentences
                VStack(alignment: .leading, spacing: 10) {
                    Text("Examples")
                        .font(.headline)

                    ForEach(vocab.exampleSentences, id: \.self) { example in
                        HStack(alignment: .top) {
                            Text("•")
                            Text(example)
                        }
                        .padding(.vertical, 4)
                    }
                }

                // Usage notes (if available)
                if let notes = vocab.usageNotes, !notes.isEmpty {
                    Divider()

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Usage Notes")
                            .font(.headline)

                        Text(notes)
                            .font(.body)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Word Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}
