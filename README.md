# Tell your Tale

Tell your Tale turns a group of strangers into co-authors of a comedic skit in 60 seconds. Pass the phone around a group — each person answers a quick icebreaker question — and on-device AI weaves every answer into one continuous story, narrates it aloud, and illustrates every chapter.

## Key Technologies

- **SwiftUI** + the **Observation framework** (`@Observable`, `@State`/`@Environment`) for MVVM architecture
- **Firebase Authentication** — email/password sign-in
- **Cloud Firestore** — real-time saved-story storage with owner-scoped security rules
- **Apple FoundationModels** — on-device LLM for icebreaker prompt generation and story-weaving, using Guided Generation (`@Generable`/`@Guide`)
- **Apple Image Playground** — on-device image generation for chapter illustrations
- **Speech framework** (`SFSpeechRecognizer`) — voice-to-text answer input
- **AVSpeechSynthesizer** — the finished story narrated aloud
- Structured concurrency (async/await, task-group-based timeouts) with guaranteed graceful fallback if on-device AI is slow or unavailable

## Screenshots

| My Tales | New Tale | Finished Story |
|---|---|---|
| ![My Tales](screenshots/01-my-tales.png) | ![New Tale](screenshots/02-new-tale.png) | ![Finished Story](screenshots/03-finished-story.png) |

## Demo Video

> 🎬 **[Add your 60-second demo video link here once uploaded to YouTube]**
>
> Once you have the YouTube link, send it to Claude and ask: *"Here is a link to a YouTube demonstration video. Please create the markup that I can paste into a GitHub README that will show the thumbnail for the video and open the video when clicked."*

## Contact

[LinkedIn — Jason Wong](https://www.linkedin.com/in/jason-wong-entrepreneur/)
