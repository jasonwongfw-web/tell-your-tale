import SwiftUI
import FirebaseAuth
import UIKit

struct MyTalesView: View {
    @Environment(AuthViewModel.self) private var authViewModel
    @State private var taleStore = TaleStore()
    @State private var selectedTale: Tale?
    @State private var isSeeding = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(taleStore.tales) { tale in
                    Button {
                        selectedTale = tale
                    } label: {
                        HStack(spacing: 12) {
                            thumbnail(for: tale)
                                .frame(width: 48, height: 48)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(tale.title).font(.headline)
                                Text(tale.playerNames.joined(separator: ", "))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                    .tint(.primary)
                }
                .onDelete { offsets in
                    for index in offsets {
                        taleStore.delete(taleStore.tales[index])
                    }
                }
            }
            .overlay {
                if taleStore.isLoading {
                    ProgressView()
                } else if taleStore.tales.isEmpty {
                    VStack(spacing: 12) {
                        ChefMascotView(size: 88)
                        Text("No Tales Yet")
                            .font(.headline)
                        Text("Start a New Tale with a few friends to see it here.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if let errorMessage = taleStore.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(.red, in: RoundedRectangle(cornerRadius: 10))
                        .padding(.horizontal)
                }
            }
            .navigationTitle(taleStore.tales.isEmpty ? "My Tales" : "My Tales (\(taleStore.tales.count))")
            .task {
                if let uid = authViewModel.user?.uid {
                    taleStore.startListening(for: uid)
                }
            }
            .sheet(item: $selectedTale) { tale in
                TaleCompleteView(tale: tale)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Sign Out", role: .destructive) {
                        taleStore.stopListening()
                        authViewModel.signOut()
                    }
                }
                #if DEBUG
                ToolbarItem(placement: .topBarTrailing) {
                    Button(isSeeding ? "Seeding…" : "Seed Example (Demo)") {
                        Task { await seedExampleTale() }
                    }
                    .font(.caption)
                    .disabled(isSeeding)
                }
                #endif
            }
        }
    }

    #if DEBUG
    private func seedExampleTale() async {
        guard let uid = authViewModel.user?.uid else { return }
        isSeeding = true
        defer { isSeeding = false }

        let scenes: [(authorName: String, narratedText: String, art: DemoArt)] = [
            ("Maya", "In a village tucked between two sleepy hills, a small lantern flickered to life on its own, floating just above the cobblestones.", .lantern),
            ("Sam", "Curious, the villagers followed the lantern into the Whispering Woods, where the trees seemed to lean in and listen.", .forest),
            ("Jordan", "Deep in a hollow, they found a dragon fast asleep atop a pile of old maps, snoring tiny puffs of silver smoke.", .dragon),
            ("The Narrator", "The dragon woke, yawned, and simply asked if anyone wanted tea - and so began the strangest, warmest friendship the village had ever known.", .celebration)
        ]

        var chapters: [Chapter] = []
        for scene in scenes {
            let imageData = TaleStore.compressForStorage(DemoArt.render(scene.art))
            chapters.append(Chapter(
                authorName: scene.authorName,
                rawTurnText: "",
                narratedText: scene.narratedText,
                imageData: imageData
            ))
        }

        let tale = Tale(
            title: "The Lantern of Whispering Woods",
            playerNames: ["Maya", "Sam", "Jordan"],
            chapters: chapters,
            createdBy: uid
        )
        await taleStore.save(tale)
    }
    #endif

    @ViewBuilder
    private func thumbnail(for tale: Tale) -> some View {
        if let data = tale.chapters.first?.imageData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage).resizable().scaledToFill()
        } else {
            Image(systemName: "book.closed")
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    MyTalesView()
        .environment(AuthViewModel())
}
