import AVFoundation
import Speech
import Observation

@Observable
final class SpeechRecognizer {
    var transcript = ""
    var isRecording = false
    var errorMessage: String?

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    // Reused across recordings rather than recreated each time - repeatedly tearing down
    // and recreating AVAudioEngine right after a fresh permission grant was triggering a
    // CoreAudio RPC timeout crash (hard abort, not a catchable Swift error) on first use.
    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    // Starting is async (authorization + settle delay), so isRecording alone can't guard
    // against rapid repeat taps - this flips synchronously the instant a tap is handled.
    private var isStarting = false

    func toggleRecording() {
        if isRecording {
            stop()
        } else if !isStarting {
            isStarting = true
            Task {
                await start()
                isStarting = false
            }
        }
    }

    private func start() async {
        let status = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
        guard status == .authorized else {
            errorMessage = "Speech recognition permission was denied."
            return
        }
        await beginRecording()
    }

    private func beginRecording() async {
        guard let recognizer, recognizer.isAvailable else {
            errorMessage = "Speech recognition is not available right now."
            return
        }
        guard !audioEngine.isRunning else { return }

        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            errorMessage = error.localizedDescription
            return
        }

        // Give the audio session a moment to fully register before touching the engine's
        // input node - doing this immediately after a fresh permission grant is what
        // triggered the crash above.
        try? await Task.sleep(for: .milliseconds(250))

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true

        let inputNode = audioEngine.inputNode
        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: inputNode.outputFormat(forBus: 0)) { buffer, _ in
            request.append(buffer)
        }

        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            errorMessage = error.localizedDescription
            inputNode.removeTap(onBus: 0)
            return
        }

        self.request = request
        isRecording = true
        errorMessage = nil

        task = recognizer.recognitionTask(with: request) { [weak self] result, error in
            if let result {
                self?.transcript = result.bestTranscription.formattedString
            }
            // Only auto-stop on a truly final result. Transient/benign errors can
            // accompany valid in-progress partial results - treating every non-nil
            // error as fatal was killing the recording mid-sentence. The user can
            // always stop manually; real framework failures simply stop producing
            // further callbacks on their own.
            if result?.isFinal == true {
                self?.stop()
            }
        }
    }

    private func stop() {
        guard audioEngine.isRunning || isRecording else { return }
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.cancel()

        request = nil
        task = nil
        isRecording = false
    }
}
