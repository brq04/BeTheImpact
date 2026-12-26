import AVFoundation
import UIKit

/// Speaks short instructions with the system voice.
protocol MachineSpeaking {
    var isSpeaking: Bool { get }
    func speak(_ text: String)
    /// A short alert: through VoiceOver when it is on, so two voices never talk over each other.
    func announce(_ text: String)
    func stop()
}

final class MachineSpeaker: MachineSpeaking {
    static let shared = MachineSpeaker()

    private let synthesizer = AVSpeechSynthesizer()

    private init() {
        Self.configureAudioSession()
    }

    /// Plays over silent mode and lowers other apps' audio. Shared with the recorded voices.
    static func configureAudioSession() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: .duckOthers)
    }

    var isSpeaking: Bool { synthesizer.isSpeaking }

    func speak(_ text: String) {
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "ar-SA")
        synthesizer.speak(utterance)
    }

    func announce(_ text: String) {
        if UIAccessibility.isVoiceOverRunning {
            UIAccessibility.post(notification: .announcement, argument: text)
        } else {
            speak(text)
        }
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }
}
