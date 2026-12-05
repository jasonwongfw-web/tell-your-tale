import SwiftUI

struct NewTaleView: View {
    @State private var playerNames: [String] = []
    @State private var newPlayerName = ""
    @State private var genre: TaleGenre = .comedy
    @State private var activeSession: SessionConfig?
    @FocusState private var playerFieldFocused: Bool

    private let playersStepColor = Color(red: 0.25, green: 0.47, blue: 0.95) // step 1: blue

    struct SessionConfig: Identifiable, Hashable {
        let id = UUID()
        let playerNames: [String]
        let genre: TaleGenre

        static func == (lhs: SessionConfig, rhs: SessionConfig) -> Bool { lhs.id == rhs.id }
        func hash(into hasher: inout Hasher) { hasher.combine(id) }
    }

    private var canBegin: Bool { playerNames.count >= 2 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    stepIndicator

                    playersStep
                    genreStep
                    beginStep
                }
                .padding(.horizontal)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color(.systemGroupedBackground))
            .safeAreaInset(edge: .bottom) {
                Color.clear.frame(height: 56)
            }
            .navigationTitle("New Tale")
            .navigationDestination(item: $activeSession) { config in
                TaleSessionView(playerNames: config.playerNames, genre: config.genre)
            }
        }
    }

    // MARK: - Step indicator

    private var stepIndicator: some View {
        HStack(spacing: 8) {
            stepDot(color: playersStepColor, done: canBegin)
            connector(active: canBegin)
            stepDot(color: genre.color, done: true)
            connector(active: canBegin)
            stepDot(color: canBegin ? .green : Color(.systemGray4), done: canBegin)
        }
        .padding(.top, 4)
        // Purely decorative progress indicator - the same information (player
        // count, readiness) is already announced via the checklist row text below.
        .accessibilityHidden(true)
    }

    private func stepDot(color: Color, done: Bool) -> some View {
        Circle()
            .fill(done ? color : color.opacity(0.25))
            .frame(width: 14, height: 14)
            .overlay(Circle().strokeBorder(color, lineWidth: 1.5))
    }

    private func connector(active: Bool) -> some View {
        Rectangle()
            .fill(active ? Color.secondary.opacity(0.5) : Color(.systemGray5))
            .frame(height: 2)
    }

    // MARK: - Step 1: Players

    private var playersStep: some View {
        StepCard(number: 1, title: "Who's playing?", color: playersStepColor) {
            VStack(alignment: .leading, spacing: 14) {
                if playerNames.isEmpty {
                    Text("Add at least 2 players to begin the tale.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 10)], alignment: .leading, spacing: 10) {
                        ForEach(playerNames, id: \.self) { name in
                            PlayerChip(name: name, color: playersStepColor) {
                                withAnimation(.spring(duration: 0.25)) {
                                    playerNames.removeAll { $0 == name }
                                }
                            }
                        }
                    }
                }

                HStack(spacing: 10) {
                    TextField("Add a player's name", text: $newPlayerName)
                        .textFieldStyle(.plain)
                        .focused($playerFieldFocused)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Color(.secondarySystemBackground), in: Capsule())
                        .submitLabel(.done)
                        .onSubmit(addPlayer)

                    Button(action: addPlayer) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(newPlayerName.trimmingCharacters(in: .whitespaces).isEmpty ? Color(.systemGray3) : playersStepColor)
                    }
                    .disabled(newPlayerName.trimmingCharacters(in: .whitespaces).isEmpty)
                    .accessibilityLabel("Add player")
                }
            }
        }
    }

    private func addPlayer() {
        let trimmed = newPlayerName.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        withAnimation(.spring(duration: 0.25)) {
            playerNames.append(trimmed)
        }
        newPlayerName = ""
        playerFieldFocused = true
    }

    // MARK: - Step 2: Genre

    private var genreStep: some View {
        StepCard(number: 2, title: "Pick a genre", color: genre.color) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(TaleGenre.allCases) { option in
                    GenreCard(genre: option, isSelected: genre == option) {
                        withAnimation(.spring(duration: 0.25)) {
                            genre = option
                        }
                    }
                }
            }
        }
    }

    // MARK: - Step 3: Begin

    private var beginStep: some View {
        StepCard(number: 3, title: "Ready to go?", color: canBegin ? .green : Color(.systemGray3)) {
            VStack(spacing: 14) {
                checklistRow(
                    label: "\(playerNames.count) player\(playerNames.count == 1 ? "" : "s") added (need 2+)",
                    satisfied: canBegin
                )
                checklistRow(label: "Genre: \(genre.rawValue)", satisfied: true)

                Button {
                    activeSession = SessionConfig(playerNames: playerNames, genre: genre)
                } label: {
                    Label("Begin the Tale", systemImage: "sparkles")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.white)
                .background(
                    LinearGradient(
                        colors: canBegin ? [genre.color, genre.color.opacity(0.7)] : [Color(.systemGray4), Color(.systemGray3)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: RoundedRectangle(cornerRadius: 16)
                )
                .disabled(!canBegin)
            }
        }
    }

    private func checklistRow(label: String, satisfied: Bool) -> some View {
        HStack(spacing: 8) {
            Image(systemName: satisfied ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(satisfied ? .green : Color(.systemGray3))
                .accessibilityHidden(true)
            Text(label)
                .font(.subheadline)
                .foregroundStyle(satisfied ? .primary : .secondary)
            Spacer()
        }
    }
}

// MARK: - Reusable step card container

private struct StepCard<Content: View>: View {
    let number: Int
    let title: String
    let color: Color
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Text("\(number)")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 26, height: 26)
                    .background(color, in: Circle())
                Text(title)
                    .font(.title3.bold())
                Spacer()
            }
            content
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(color.opacity(0.35), lineWidth: 1.5)
        )
        .shadow(color: color.opacity(0.12), radius: 8, y: 4)
    }
}

// MARK: - Player chip

private struct PlayerChip: View {
    let name: String
    let color: Color
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            Text(name)
                .font(.subheadline.weight(.medium))
                .lineLimit(1)
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 15))
            }
            .accessibilityLabel("Remove \(name)")
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(color, in: Capsule())
    }
}

// MARK: - Genre card

private struct GenreCard: View {
    let genre: TaleGenre
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: genre.icon)
                    .font(.system(size: 26))
                Text(genre.rawValue)
                    .font(.subheadline.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .foregroundStyle(isSelected ? .white : genre.color)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? genre.color : genre.color.opacity(0.12))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(genre.color, lineWidth: isSelected ? 0 : 1.5)
            )
            .scaleEffect(isSelected ? 1.03 : 1.0)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

#Preview {
    NewTaleView()
        .environment(AuthViewModel())
}
