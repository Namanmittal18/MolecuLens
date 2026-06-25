import Foundation
import Speech
import AVFoundation

@MainActor
final class VoiceInputManager: ObservableObject {

    @Published var isRecording: Bool = false
    @Published var permissionError: String? = nil

    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask:    SFSpeechRecognitionTask?
    private let audioEngine        = AVAudioEngine()
    private var tapInstalled       = false
    private var autoStopTask:      Task<Void, Never>? = nil

    func startRecording(completion: @escaping (String) -> Void) {
        permissionError = nil
        
        SFSpeechRecognizer.requestAuthorization { [weak self] speechStatus in
            DispatchQueue.main.async {
                guard let self else { return }
                guard speechStatus == .authorized else {
                    self.permissionError = "Speech recognition not authorized. Enable it in Settings → Privacy."
                    return
                }
                
                AVAudioSession.sharedInstance().requestRecordPermission { granted in
                    DispatchQueue.main.async {
                        guard granted else {
                            self.permissionError = "Microphone access not granted. Enable it in Settings → Privacy."
                            return
                        }
                        self.beginSession(completion: completion)
                    }
                }
            }
        }
    }

    private func beginSession(completion: @escaping (String) -> Void) {
        stopRecording()   

        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            permissionError = "Audio session error: \(error.localizedDescription)"
            return
        }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true   
        recognitionRequest = request

        let inputNode = audioEngine.inputNode
        let format    = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
        }
        tapInstalled = true

        do {
            audioEngine.prepare()
            try audioEngine.start()
        } catch {
            removeTapSafely()
            permissionError = "Could not start microphone: \(error.localizedDescription)"
            return
        }

        recognitionTask = speechRecognizer?.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }
            if let result, result.isFinal {
                let text = result.bestTranscription.formattedString
                Task { @MainActor [weak self] in
                    self?.stopRecording()
                    completion(text)
                }
            }
            if let error, (error as NSError).code != 301  {
                Task { @MainActor [weak self] in
                    self?.stopRecording()
                }
            }
        }

        isRecording = true

        autoStopTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(7))
            self?.stopRecording()
        }
    }

    func stopRecording() {
        autoStopTask?.cancel()
        autoStopTask = nil

        if audioEngine.isRunning {
            audioEngine.stop()
        }
        removeTapSafely()
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionRequest = nil
        recognitionTask    = nil
        isRecording        = false

        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func removeTapSafely() {
        guard tapInstalled else { return }
        audioEngine.inputNode.removeTap(onBus: 0)
        tapInstalled = false
    }
}
