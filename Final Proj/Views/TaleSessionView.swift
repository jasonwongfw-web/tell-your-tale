import SwiftUI
import UIKit
import FoundationModels

struct TaleSessionView: View {
    let playerNames: [String]
    let genre: TaleGenre

    @State private var engine = TaleWeaverEngine()
    @State private var speechRecognizer = SpeechRecognizer()
    @State private var turns: [PlayerTurn] = []
    @State private var currentPlayerIndex = 0
    @State private var turnText = ""
    @State private var currentPrompt: String?
    @State private var isGeneratingPrompt = false
    @State private var errorMessage: String?
    @State private var unavailableReason: String?
    @State private var sessionStarted = false
    @State private var isFinished = false
    @State private var isListeningPulseVisible = false

    private static let fallbackPrompts = [
        "What's something funny you'd add to this skit?",
        "What's the weirdest thing you'd bring to this scene?",
        "What's a ridiculous excuse your character could give right now?"
    ]

    init(playerNames: [String], genre: TaleGenre) {
        self.playerNames = playerNames
        self.genre = genre
    }

    private var isComplete: Bool {
        currentPlayerIndex >= playerNames.count
    }

    private var currentPlayerName: String {
        playerNames[min(currentPlayerIndex, playerNames.count - 1)]
    }

    var body: some View {
        VStack(spacing: 20) {
            ChefMascotView(size: 80, tint: genre.color)

            VStack(spacing: 4) {
                Label(genre.rawValue, systemImage: genre.icon)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(genre.color)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(genre.color.opacity(0.15), in: Capsule())

                Text("\(currentPlayerName)'s turn!")
                    .font(.title.bold())
            }

            if let unavailableReason {
                Label {
                    Text("AI story-weaving needs an Apple Intelligence-capable device: \(unavailableReason)")
                } icon: {
                    Image(systemName: "sparkles.slash")
                }
                .font(.footnote)
                .foregroundStyle(.orange)
                .padding(.horizontal)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(turns.enumerated()), id: \.offset) { _, turn in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(turn.playerName).font(.caption.bold()).foregroundStyle(.secondary)
                            Text(turn.answer).font(.body)
                        }
                        .transition(.opacity)
                    }
                }
                .padding(.horizontal)
                .animation(.spring, value: turns.count)
            }

            Spacer()

            VStack(spacing: 12) {
                if isGeneratingPrompt {
                    ProgressView("Thinking of a question…")
                } else if let currentPrompt {
                    Text(currentPrompt)
                        .font(.title3.bold())
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(genre.color.opacity(0.4), lineWidth: 1.5)
                        )
                }

                TextField("Your answer…", text: $turnText, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(1...3)

                Button {
                    speechRecognizer.toggleRecording()
                } label: {
                    Label(
                        speechRecognizer.isRecording ? "Stop Listening" : "Speak Your Answer",
                        systemImage: speechRecognizer.isRecording ? "mic.fill" : "mic"
                    )
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.white)
                .background(
                    speechRecognizer.isRecording ? Color.red : genre.color,
                    in: RoundedRectangle(cornerRadius: 14)
                )

                if speechRecognizer.isRecording {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 8, height: 8)
                            .opacity(isListeningPulseVisible ? 1 : 0.2)
                            .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: isListeningPulseVisible)
                            .onAppear { isListeningPulseVisible = true }
                            .accessibilityHidden(true)
                        Text("Listening…")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.red)
                    }
                }

                if let speechError = speechRecognizer.errorMessage {
                    Text(speechError).font(.caption).foregroundStyle(.red)
                }

                Button {
                    submitTurn()
                } label: {
                    Text("Submit Answer")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.white)
                .background(
                    turnText.trimmingCharacters(in: .whitespaces).isEmpty ? Color(.systemGray4) : genre.color,
                    in: RoundedRectangle(cornerRadius: 14)
                )
                .disabled(turnText.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.horizontal)
            .layoutPriority(1)

            if let errorMessage {
                Text(errorMessage).font(.footnote).foregroundStyle(.red)
            }
        }
        .padding()
        .tint(genre.color)
        .navigationTitle(genre.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: currentPlayerIndex) {
            if !sessionStarted {
                sessionStarted = true
                let availability = engine.checkAvailability()
                switch availability {
                case .available:
                    engine.startSession(genre: genre)
                case .unavailable(let reason):
                    unavailableReason = "\(reason)"
                }
            }
            guard !isComplete else { return }
            await loadPrompt()
        }
        .onChange(of: speechRecognizer.isRecording) { wasRecording, isRecording in
            isListeningPulseVisible = false
            // Commit the transcript once listening stops, rather than rewriting the
            // answer field on every partial result while still speaking.
            if wasRecording, !isRecording, !speechRecognizer.transcript.isEmpty {
                turnText = speechRecognizer.transcript
            }
        }
        .fullScreenCover(isPresented: $isFinished) {
            TaleCompleteView(turns: turns, genre: genre, playerNames: playerNames, engine: engine)
        }
    }

    private func loadPrompt() async {
        guard unavailableReason == nil else {
            currentPrompt = Self.fallbackPrompts.randomElement()
            return
        }
        isGeneratingPrompt = true
        defer { isGeneratingPrompt = false }
        do {
            currentPrompt = try await engine.generatePrompt(for: currentPlayerName)
        } catch {
            currentPrompt = Self.fallbackPrompts.randomElement()
        }
    }

    /// Just records the turn and moves on immediately - all AI story-weaving now
    /// happens once, in a single batched call, after everyone has answered.
    /// Each player gets exactly one turn; once the last player has gone, this
    /// automatically advances to the final narrative.
    private func submitTurn() {
        turns.append(PlayerTurn(
            playerName: currentPlayerName,
            question: currentPrompt ?? "",
            answer: turnText
        ))

        turnText = ""
        speechRecognizer.transcript = ""
        currentPrompt = nil
        currentPlayerIndex += 1

        if isComplete {
            isFinished = true
        }
    }
}

#Preview {
    NavigationStack {
        TaleSessionView(playerNames: ["Maya", "Sam"], genre: .fairyTale)
    }
}
