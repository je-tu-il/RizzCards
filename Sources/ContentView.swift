import SwiftUI
import UIKit

struct ContentView: View {
    @ObservedObject var store: StoreManager
    @State private var selectedCategory = "Openers"
    @State private var draftText = ""
    @State private var copiedIndex: Int?
    @State private var showPaywall = false

    private let categories: [(String, Bool, [String])] = [
        ("Openers", false, [
            "Quick debate: pineapple on pizza—criminal offense or elite taste?",
            "You look like someone who has a very strong opinion about coffee.",
            "I'm convinced your camera roll has at least one chaotic story.",
            "Be honest: are you actually mysterious or just bad at replying?"
        ]),
        ("Comebacks", true, [
            "Bold of you to assume I'm not already your favorite notification.",
            "That sounded way smoother in my head—let's pretend I crushed it.",
            "Careful, keep talking like that and I'll have to plan a date."
        ]),
        ("Date Ideas", true, [
            "Sunset walk + rating the weirdest snacks at a local market.",
            "Late-night bookstore challenge: pick a book for each other under $15.",
            "Street food crawl where we split everything and score each spot."
        ])
    ]

    private var activeLines: [String] {
        categories.first(where: { $0.0 == selectedCategory })?.2 ?? []
    }

    private var toneScore: (label: String, color: Color, tip: String) {
        let trimmed = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return ("Type a draft text above", .secondary, "We'll check warmth, energy & clarity locally.")
        }
        let words = trimmed.split(separator: " ").count
        let hasQuestion = trimmed.contains("?")
        if words <= 2 && !hasQuestion {
            return ("Too Dry", .red, "Add a playful hook or an open question.")
        } else if hasQuestion && words >= 4 && words <= 22 {
            return ("Confident & Engaging", .green, "Great length + invites an easy reply.")
        } else if words > 30 {
            return ("A Bit Long", .orange, "Trim it down to 1–2 punchy sentences.")
        } else {
            return ("Solid Vibe", .blue, "Tip: ending with a light question boosts replies.")
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    // Text Tone Analyzer
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Label("Text Tone Lab", systemImage: "wand.and.stars")
                                .font(.headline)
                            Spacer()
                            Text(toneScore.label)
                                .font(.caption.bold())
                                .foregroundStyle(toneScore.color)
                        }

                        TextField("Paste or draft a text before sending...", text: $draftText, axis: .vertical)
                            .lineLimit(2...4)
                            .textFieldStyle(.roundedBorder)

                        Text(toneScore.tip)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20))

                    // Category Tabs
                    HStack(spacing: 10) {
                        ForEach(categories, id: \.0) { cat in
                            Button {
                                if cat.1 && !store.isPro {
                                    showPaywall = true
                                } else {
                                    selectedCategory = cat.0
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Text(cat.0)
                                    if cat.1 && !store.isPro {
                                        Image(systemName: "lock.fill").font(.caption2)
                                    }
                                }
                                .font(.subheadline.bold())
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(selectedCategory == cat.0 ? Color.pink : Color(.secondarySystemBackground), in: Capsule())
                                .foregroundStyle(.white)
                            }
                        }
                    }

                    // Cards List
                    VStack(spacing: 12) {
                        ForEach(Array(activeLines.enumerated()), id: \.offset) { idx, line in
                            HStack(alignment: .top, spacing: 12) {
                                Text(line)
                                    .font(.body)
                                Spacer()
                                Button {
                                    UIPasteboard.general.string = line
                                    copiedIndex = idx
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                } label: {
                                    Image(systemName: copiedIndex == idx ? "checkmark.circle.fill" : "doc.on.doc")
                                        .foregroundStyle(copiedIndex == idx ? .green : .pink)
                                }
                            }
                            .padding()
                            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("RizzCards")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showPaywall = true } label: {
                        Image(systemName: "crown.fill").foregroundStyle(.yellow)
                    }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView(store: store)
            }
        }
    }
}
