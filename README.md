# Tell Your Tale 📖

**Come with a stranger. Leave with a story.**

Tell Your Tale is an icebreaker iOS app that turns strangers into co-authors. Add the players, pick a genre, and take turns answering playful AI-generated questions. The app then weaves everyone's answers into one short story you created together.

Built for the **#BCSwift Student App Showcase** at Boston College.

---

## 🎬 Demo Video

[![Tell Your Tale – 60 second demo](https://img.youtube.com/vi/hfum8rAAKuQ/hqdefault.jpg)](https://youtu.be/hfum8rAAKuQ)

▶️ [Watch the 60-second demo on YouTube](https://youtu.be/hfum8rAAKuQ)

---

## 📱 Screenshots

| My Tales | New Tale | Finished Story |
|:---:|:---:|:---:|
| <img src="screenshots/01-my-tales.png" width="200"> | <img src="screenshots/02-new-tale.png" width="200"> | <img src="screenshots/03-finished-story.png" width="200"> |

---

## ✨ Features

- **Account sign-in** with email and password (Firebase Authentication)
- **Multiplayer on one phone**: add two or more players and pass the phone around
- **Five genres**: Fairy Tale, Sci-Fi, Mystery, Comedy and Spooky
- **AI-generated questions**: each player gets a fun, genre-themed prompt on their turn
- **Speak or type your answer**, using voice input or the keyboard
- **AI story generation**: everyone's answers are woven into one short story, narrated aloud and illustrated
- **My Tales**: a library of your past stories that you can reread and share

---

## 🛠️ Built With

- Swift & SwiftUI, Observation framework (`@Observable`)
- Firebase Authentication & Cloud Firestore
- Apple **FoundationModels** — on-device LLM for questions and story-weaving (Guided Generation with `@Generable`/`@Guide`)
- Apple **Image Playground** — on-device illustration generation
- Apple **Speech** framework — voice-to-text answer input
- **AVSpeechSynthesizer** — the finished story narrated aloud

---

## 🚀 Getting Started

1. Clone the repo:
   `git clone https://github.com/jasonwongfw-web/tell-your-tale.git`
2. Open the project in Xcode.
3. Add your own `GoogleService-Info.plist` from the Firebase console. It isn't included in this repo.
4. Build and run on a device or simulator running iOS 26+. (AI question/story generation and illustration require Apple Intelligence-capable hardware; on other devices the app still runs and falls back to a local story template.)

---

## 👤 Author

**Jason Wong**: Queen's University Belfast, on exchange at Boston College Carroll School of Management
