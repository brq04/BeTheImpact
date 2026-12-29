import SwiftUI
import Combine
import UIKit
import CoreImage
import CoreText
@preconcurrency import CoreML
@preconcurrency import Vision
@preconcurrency import AVFoundation

/// The machines' voice: the recorded files of the team, and the same system voice as the coach for what has no recording.
/// No VoiceOver announcements, so the user hears one voice.
@MainActor
final class Speaker {
    static let shared = Speaker()
    private let synthesizer = AVSpeechSynthesizer()
    private var player: AVAudioPlayer?

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    var isSpeaking: Bool { synthesizer.isSpeaking || (player?.isPlaying ?? false) }

    /// Plays `machine_leg_press.mp3`. Returns false when there is no such recording, and then nothing plays.
    @discardableResult
    func play(recording name: String) -> Bool {
        stop()
        guard let url = Bundle.main.url(forResource: name, withExtension: "mp3"),
              let newPlayer = try? AVAudioPlayer(contentsOf: url) else { return false }
        newPlayer.prepareToPlay()
        player = newPlayer
        return newPlayer.play()
    }

    func speak(_ text: String) {
        stop()
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: Locale.appVoiceLanguage)
        synthesizer.speak(utterance)
    }

    /// A short hint. Same voice as everything else.
    func announce(_ text: String) { speak(text) }

    func stop() {
        player?.stop()
        player = nil
        synthesizer.stopSpeaking(at: .immediate)
    }
}
