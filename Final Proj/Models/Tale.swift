import FirebaseFirestore
import SwiftUI

struct Chapter: Codable {
    var authorName: String
    var rawTurnText: String
    var narratedText: String
    // Stored directly in the Firestore document (compressed, well under the 1MB
    // document cap) rather than Firebase Storage, to avoid requiring a paid Blaze plan.
    var imageData: Data?
}

struct Tale: Identifiable, Codable {
    @DocumentID var id: String?
    var title: String
    var playerNames: [String]
    var chapters: [Chapter]
    var createdBy: String
    var createdAt: Date

    init(
        id: String? = nil,
        title: String = "An Unfinished Tale",
        playerNames: [String] = [],
        chapters: [Chapter] = [],
        createdBy: String = "",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.playerNames = playerNames
        self.chapters = chapters
        self.createdBy = createdBy
        self.createdAt = createdAt
    }
}

enum TaleGenre: String, CaseIterable, Identifiable {
    case fairyTale = "Fairy Tale"
    case scifi = "Sci-Fi"
    case mystery = "Mystery"
    case comedy = "Comedy"
    case spooky = "Spooky"

    var id: String { rawValue }

    /// A distinct accent color per genre, used to theme the New Tale wizard
    /// and the in-progress tale session so each genre (and each step of
    /// setup) feels visually distinct.
    var color: Color {
        switch self {
        case .fairyTale: return Color(red: 0.62, green: 0.38, blue: 0.92) // violet
        case .scifi: return Color(red: 0.15, green: 0.70, blue: 0.85) // cyan
        case .mystery: return Color(red: 0.30, green: 0.32, blue: 0.68) // indigo
        case .comedy: return Color(red: 0.98, green: 0.60, blue: 0.15) // orange
        case .spooky: return Color(red: 0.25, green: 0.55, blue: 0.35) // eerie green
        }
    }

    var icon: String {
        switch self {
        case .fairyTale: return "wand.and.stars"
        case .scifi: return "atom"
        case .mystery: return "magnifyingglass"
        case .comedy: return "theatermasks.fill"
        case .spooky: return "moon.stars.fill"
        }
    }
}
