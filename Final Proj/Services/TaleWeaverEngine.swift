import Foundation
import FoundationModels
import Observation

@Generable
struct PromptQuestion {
    @Guide(description: "A short, fun, slightly shocking-but-easy-to-answer icebreaker question for the player to answer out loud, fitting a comedic skit")
    var question: String
}

@Generable
struct FullTale {
    @Guide(description: "A short, fun title for the whole story")
    var title: String
    @Guide(description: "One continuous narration, a couple sentences per turn in order, weaving every player's answer into one escalating PG-rated comedic skit")
    var story: String
    @Guide(description: "A short, vivid visual description of the story's single most iconic moment, written for an illustrator")
    var illustrationPrompt: String
}

struct PlayerTurn {
    let playerName: String
    let question: String
    let answer: String
}

@Observable
final class TaleWeaverEngine {
    private var session: LanguageModelSession?

    func checkAvailability() -> SystemLanguageModel.Availability {
        SystemLanguageModel.default.availability
    }

    func startSession(genre: TaleGenre) {
        session = LanguageModelSession(
            instructions: """
            You are a warm, witty host running a live group icebreaker game shaped like a \(genre.rawValue.lowercased()) skit. \
            A group of strangers passes a phone around. Each round, you ask the current player a short, fun, \
            slightly shocking-but-easy-to-answer question, then weave their out-loud answer into one continuous, \
            escalating skit - keeping character names and plot details consistent from round to round. \
            Keep it PG-rated, fun, and inclusive. Never break character to mention you are an AI.
            """
        )
    }

    func generatePrompt(for playerName: String) async throws -> String {
        guard let session else { throw TaleWeaverError.noSession }
        return try await withTimeout(seconds: 12) {
            let response = try await session.respond(
                to: "It's \(playerName)'s turn. Ask them a short, fun, slightly shocking-but-easy-to-answer icebreaker question that fits where the skit is right now.",
                generating: PromptQuestion.self
            )
            return response.content.question
        }
    }

    /// Weaves every player's turn into one finished skit in a single call, made once
    /// after everyone has answered - this replaces making one AI call per turn, which
    /// was both slow during live play and narrated/voiced each answer in isolation.
    func weaveFullTale(turns: [PlayerTurn]) async throws -> FullTale {
        guard let session else { throw TaleWeaverError.noSession }
        let turnsDescription = turns
            .map { "\($0.playerName) was asked \"\($0.question)\" and answered \"\($0.answer)\"." }
            .joined(separator: " ")
        return try await withTimeout(seconds: 20) {
            let response = try await session.respond(
                to: """
                Here are all the turns from the group, in order: \(turnsDescription)
                Weave all of these into one continuous, escalating comedic skit, and give the \
                whole thing a short, fun title.
                """,
                generating: FullTale.self
            )
            return response.content
        }
    }

    /// A slow/unavailable on-device model should never dead-end the game - this builds a
    /// complete, presentable tale straight from the raw answers, no AI required, so
    /// finishing a tale always succeeds even if the model call above fails or times out.
    static func localFallbackTale(turns: [PlayerTurn], genre: TaleGenre) -> FullTale {
        let reactions = [
            "Everyone burst out laughing.",
            "The whole group gasped.",
            "Nobody saw that coming.",
            "Somehow, it made perfect sense.",
            "The skit immediately took a turn for the weirder."
        ]
        let story = turns.enumerated()
            .map { index, turn in
                "\(turn.playerName) was asked \"\(turn.question)\" and said: \"\(turn.answer)\" \(reactions[index % reactions.count])"
            }
            .joined(separator: " ")
        let title = "The \(genre.rawValue) Adventure of \(turns.map(\.playerName).joined(separator: " & "))"
        return FullTale(
            title: title,
            story: story,
            illustrationPrompt: "A fun, colorful \(genre.rawValue.lowercased()) scene celebrating a group's shared adventure"
        )
    }

    /// Model calls can occasionally stall for 15-20s (seen on Simulator) before resolving -
    /// too long for a live demo. Race against a deadline and fall back rather than hang.
    private func withTimeout<T>(seconds: Double, operation: @escaping () async throws -> T) async throws -> T {
        try await withThrowingTaskGroup(of: T.self) { group in
            group.addTask { try await operation() }
            group.addTask {
                try await Task.sleep(for: .seconds(seconds))
                throw TaleWeaverError.timedOut
            }
            guard let result = try await group.next() else { throw TaleWeaverError.timedOut }
            group.cancelAll()
            return result
        }
    }

    enum TaleWeaverError: LocalizedError {
        case noSession
        case timedOut
        var errorDescription: String? {
            switch self {
            case .noSession: "The story session hasn't started yet."
            case .timedOut: "The narrator took too long to respond."
            }
        }
    }
}
