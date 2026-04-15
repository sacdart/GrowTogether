import AVFoundation
import Foundation

enum LastVideoCueAudioServiceError: LocalizedError {
    case couldNotStartRecording
    case noSavedRecording

    var errorDescription: String? {
        switch self {
        case .couldNotStartRecording:
            return "The app could not start recording. Please try again."
        case .noSavedRecording:
            return "There is no saved parent recording yet."
        }
    }
}

@MainActor
final class LastVideoCueAudioService {
    private enum Constants {
        static let defaultRecordingFileName = "parent-last-video-cue.m4a"
    }

    private let fileManager = FileManager.default
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var audioRecorder: AVAudioRecorder?
    private var audioPlayer: AVAudioPlayer?

    func playCue(
        text: String,
        settings: LastVideoCueSettings,
        homeLanguage: String?
    ) {
        stopPlayback()

        switch settings.audioMode {
        case .textOnly:
            return
        case .spokenCue:
            speak(text: text, style: settings.voiceStyle, homeLanguage: homeLanguage)
        case .parentRecording:
            if let fileName = settings.parentRecordingFileName, hasRecording(named: fileName) {
                do {
                    try playRecording(named: fileName)
                } catch {
                    speak(text: text, style: settings.voiceStyle, homeLanguage: homeLanguage)
                }
            } else {
                speak(text: text, style: settings.voiceStyle, homeLanguage: homeLanguage)
            }
        }
    }

    func stopPlayback() {
        speechSynthesizer.stopSpeaking(at: .immediate)
        audioPlayer?.stop()
        audioPlayer = nil
    }

    func requestRecordPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    func startRecording(existingFileName: String?) throws -> String {
        stopPlayback()
        audioRecorder?.stop()

        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
        try session.setActive(true)

        let fileName = existingFileName ?? Constants.defaultRecordingFileName
        let url = try recordingURL(named: fileName)
        if fileManager.fileExists(atPath: url.path) {
            try? fileManager.removeItem(at: url)
        }

        let recorder = try AVAudioRecorder(
            url: url,
            settings: [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
        )

        recorder.prepareToRecord()
        guard recorder.record() else {
            throw LastVideoCueAudioServiceError.couldNotStartRecording
        }

        audioRecorder = recorder
        return fileName
    }

    func stopRecording() -> String? {
        guard let recorder = audioRecorder else { return nil }

        recorder.stop()
        audioRecorder = nil

        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
        return recorder.url.lastPathComponent
    }

    func deleteRecording(named fileName: String?) {
        guard let fileName else { return }

        if let audioRecorder, audioRecorder.url.lastPathComponent == fileName {
            audioRecorder.stop()
            self.audioRecorder = nil
        }

        guard let url = try? recordingURL(named: fileName) else { return }
        try? fileManager.removeItem(at: url)
    }

    func hasRecording(named fileName: String?) -> Bool {
        guard let fileName, let url = try? recordingURL(named: fileName) else { return false }
        return fileManager.fileExists(atPath: url.path)
    }

    private func playRecording(named fileName: String) throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback, mode: .default, options: [.duckOthers])
        try session.setActive(true)

        let url = try recordingURL(named: fileName)
        audioPlayer = try AVAudioPlayer(contentsOf: url)
        audioPlayer?.prepareToPlay()
        audioPlayer?.play()
    }

    private func speak(text: String, style: LastVideoCueVoiceStyle, homeLanguage: String?) {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: preferredVoiceLanguage(from: homeLanguage))
        utterance.volume = 1

        switch style {
        case .gentle:
            utterance.rate = 0.42
            utterance.pitchMultiplier = 0.92
        case .warm:
            utterance.rate = 0.46
            utterance.pitchMultiplier = 1.0
        case .playful:
            utterance.rate = 0.5
            utterance.pitchMultiplier = 1.1
        }

        speechSynthesizer.speak(utterance)
    }

    private func preferredVoiceLanguage(from homeLanguage: String?) -> String {
        guard let homeLanguage else {
            return Locale.preferredLanguages.first ?? "en-US"
        }

        let normalized = homeLanguage.lowercased()
        let mappings: [(String, String)] = [
            ("cantonese", "zh-HK"),
            ("mandarin", "zh-CN"),
            ("chinese", "zh-CN"),
            ("english", "en-US"),
            ("spanish", "es-ES"),
            ("french", "fr-FR"),
            ("german", "de-DE"),
            ("japanese", "ja-JP"),
            ("korean", "ko-KR")
        ]

        if let match = mappings.first(where: { normalized.contains($0.0) }) {
            return match.1
        }

        return Locale.preferredLanguages.first ?? "en-US"
    }

    private func recordingURL(named fileName: String) throws -> URL {
        let directory = try recordingsDirectory()
        return directory.appendingPathComponent(fileName)
    }

    private func recordingsDirectory() throws -> URL {
        let directory = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("LastVideoCue", isDirectory: true)

        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }
}
