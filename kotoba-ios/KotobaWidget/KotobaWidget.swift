//
//  KotobaWidget.swift
//  KotobaWidget
//
//  Created by Kotoba Team
//

import WidgetKit
import SwiftUI

struct VocabEntry: TimelineEntry {
    let date: Date
    let vocab: Vocabulary?
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> VocabEntry {
        VocabEntry(date: Date(), vocab: sampleVocab)
    }

    func getSnapshot(in context: Context, completion: @escaping (VocabEntry) -> Void) {
        let entry = VocabEntry(date: Date(), vocab: loadVocabFromUserDefaults())
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<VocabEntry>) -> Void) {
        let currentDate = Date()
        let vocab = loadVocabFromUserDefaults()

        // Create entry for now
        let entry = VocabEntry(date: currentDate, vocab: vocab)

        // Schedule next update at midnight
        let midnight = Calendar.current.startOfDay(for: currentDate.addingTimeInterval(86400))

        let timeline = Timeline(entries: [entry], policy: .after(midnight))
        completion(timeline)
    }

    private func loadVocabFromUserDefaults() -> Vocabulary? {
        let defaults = UserDefaults(suiteName: AppGroupConstants.groupIdentifier)

        guard let data = defaults?.data(forKey: AppGroupConstants.widgetVocabKey),
              let vocab = try? JSONDecoder().decode(Vocabulary.self, from: data) else {
            return nil
        }

        return vocab
    }

    private var sampleVocab: Vocabulary {
        Vocabulary(
            id: "sample",
            word: "諦める",
            reading: "あきらめる",
            shortMeaning: "to give up",
            detailedExplanation: "",
            exampleSentences: [],
            usageNotes: nil,
            jlptLevel: "N4",
            indexPosition: 0,
            createdAt: Date()
        )
    }
}

struct KotobaWidgetEntryView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        if let vocab = entry.vocab {
            switch family {
            case .systemSmall:
                SmallWidgetView(vocab: vocab)
            case .systemMedium:
                MediumWidgetView(vocab: vocab)
            default:
                SmallWidgetView(vocab: vocab)
            }
        } else {
            Text("No word available")
                .font(.caption)
        }
    }
}

struct SmallWidgetView: View {
    let vocab: Vocabulary

    var body: some View {
        VStack(spacing: 8) {
            Text(vocab.word)
                .font(.title)
                .fontWeight(.bold)
                .minimumScaleFactor(0.5)
                .lineLimit(1)

            Text(vocab.reading)
                .font(.caption)
                .foregroundColor(.secondary)

            Spacer()

            Text(vocab.shortMeaning)
                .font(.footnote)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .padding()
        .widgetURL(URL(string: "kotoba://word/\(vocab.id)")!)
    }
}

struct MediumWidgetView: View {
    let vocab: Vocabulary

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text(vocab.word)
                    .font(.title)
                    .fontWeight(.bold)

                Text(vocab.reading)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Spacer()

                Text(vocab.shortMeaning)
                    .font(.body)

                Text("Tap for details")
                    .font(.caption2)
                    .foregroundColor(.blue)
            }

            Spacer()

            VStack {
                Spacer()
                Text(vocab.jlptLevel)
                    .font(.caption)
                    .padding(6)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(6)
            }
        }
        .padding()
        .widgetURL(URL(string: "kotoba://word/\(vocab.id)")!)
    }
}

@main
struct KotobaWidget: Widget {
    let kind: String = "KotobaWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            KotobaWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Daily Vocabulary")
        .description("See your daily Japanese vocabulary word")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
