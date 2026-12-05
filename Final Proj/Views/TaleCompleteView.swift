import SwiftUI
import UIKit
import FirebaseAuth

struct TaleCompleteView: View {
    @Environment(AuthViewModel.self) private var authViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var tale: Tale
    private let turns: [PlayerTurn]
    private let genre: TaleGenre?
    private let engine: TaleWeaverEngine?
    let isReadOnly: Bool

    @State private var taleStore = TaleStore()
    @State private var voiceNarrator = VoiceNarrator()
    @State private var isFinalizing: Bool
    @State private var statusMessage = "The narrator is weaving the tale…"
    @State private var errorMessage: String?

    /// Read-only playback of an already-saved tale (opened from "My Tales").
    init(tale: Tale) {
        self.turns = []
        self.genre = nil
        self.engine = nil
        self.isReadOnly = true
        _tale = State(initialValue: tale)
        _isFinalizing = State(initialValue: false)
    }

    /// Finishing a live session: weaves all recorded turns into a brand new tale.
    init(turns: [PlayerTurn], genre: TaleGenre, playerNames: [String], engine: TaleWeaverEngine) {
        self.turns = turns
        self.genre = genre
        self.engine = engine
        self.isReadOnly = false
        _tale = State(initialValue: Tale(playerNames: playerNames))
        _isFinalizing = State(initialValue: true)
    }

    var body: some View {
        NavigationStack {
            Group {
                if isFinalizing {
                    VStack(spacing: 16) {
                        ChefMascotView(size: 90)
                        ProgressView(statusMessage)
                    }
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            Text(tale.title)
                                .font(.largeTitle.bold())
                            Text(tale.playerNames.joined(separator: ", "))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            ForEach(Array(tale.chapters.enumerated()), id: \.offset) { _, chapter in
                                VStack(alignment: .leading, spacing: 8) {
                                    chapterImage(for: chapter)
                                        .frame(maxWidth: .infinity)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))

                                    Text(chapter.authorName)
                                        .font(.caption.bold())
                                        .foregroundStyle(.secondary)
                                    Text(chapter.narratedText)
                                        .font(.body)
                                }
                            }

                            if let errorMessage {
                                Text(errorMessage).foregroundStyle(.red).font(.footnote)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle(isFinalizing ? "" : tale.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !isFinalizing {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: shareText)
                    }
                }
            }
            .task {
                if isFinalizing {
                    await finalize()
                }
            }
        }
    }

    @ViewBuilder
    private func chapterImage(for chapter: Chapter) -> some View {
        if let data = chapter.imageData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFit()
                // Decorative companion to the narration text, which already fully
                // conveys the story content - hidden so VoiceOver doesn't announce
                // a bare, undescribed "image" per chapter.
                .accessibilityHidden(true)
        }
    }

    private var shareText: String {
        var text = "\(tale.title)\n\n"
        for chapter in tale.chapters {
            text += "\(chapter.narratedText)\n\n"
        }
        text += "— Woven together by \(tale.playerNames.joined(separator: ", ")) with Tell your Tale"
        return text
    }

    private func finalize() async {
        guard let engine, let genre else {
            errorMessage = "Missing story session."
            isFinalizing = false
            return
        }

        statusMessage = "The narrator is weaving the tale…"
        let fullTale: FullTale
        do {
            fullTale = try await engine.weaveFullTale(turns: turns)
        } catch {
            // Never dead-end on a slow/unavailable model - fall back to a
            // guaranteed, deterministic story built from the raw answers so
            // finishing a tale always succeeds.
            fullTale = TaleWeaverEngine.localFallbackTale(turns: turns, genre: genre)
        }

        tale.title = fullTale.title

        // A failed illustration never blocks the rest of the story from being saved.
        statusMessage = "Illustrating the story…"
        var imageData: Data?
        do {
            let raw = try await IllustrationService.illustrate(prompt: fullTale.illustrationPrompt)
            imageData = TaleStore.compressForStorage(raw)
        } catch {
            imageData = nil
        }

        tale.chapters = [Chapter(
            authorName: "The Narrator",
            rawTurnText: "",
            narratedText: fullTale.story,
            imageData: imageData
        )]
        tale.createdBy = authViewModel.user?.uid ?? ""

        // Narrate the finished story aloud now, all at once, only after every
        // player has had their turn - not per turn during live play.
        voiceNarrator.speak(fullTale.story)

        statusMessage = "Saving your tale…"
        if let savedID = await taleStore.save(tale) {
            tale.id = savedID
        }
        isFinalizing = false
    }
}

#Preview {
    TaleCompleteView(tale: Tale(title: "The Wandering Lantern", playerNames: ["Maya", "Sam"]))
        .environment(AuthViewModel())
}
