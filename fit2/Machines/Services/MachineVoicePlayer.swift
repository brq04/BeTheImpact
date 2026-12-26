import AVFoundation

/// Plays the recorded voice of a machine. If a recording is missing, the system voice reads the text instead.
protocol MachineVoicePlaying {
    var isPlaying: Bool { get }
    /// What we say when the machine is recognised: its name and one line about it.
    func playIntro(of machine: Machine)
    /// The full explanation.
    func playGuide(of machine: Machine)
    func stop()
}

final class MachineVoicePlayer: MachineVoicePlaying {
    static let shared = MachineVoicePlayer()

    private let speaker: MachineSpeaking
    private let bundle: Bundle
    private var player: AVAudioPlayer?

    init(speaker: MachineSpeaking = MachineSpeaker.shared, bundle: Bundle = .main) {
        self.speaker = speaker
        self.bundle = bundle
        MachineSpeaker.configureAudioSession()
    }

    var isPlaying: Bool {
        (player?.isPlaying ?? false) || speaker.isSpeaking
    }

    func playIntro(of machine: Machine) {
        stop()
        if !play(file: machine.introVoiceFile) {
            speaker.announce(MachineText.recognised(machine))
        }
    }

    func playGuide(of machine: Machine) {
        stop()
        if !play(file: machine.guideVoiceFile) {
            speaker.speak(machine.spokenGuide)
        }
    }

    func stop() {
        player?.stop()
        player = nil
        speaker.stop()
    }

    /// Returns false when there is no such recording, or it cannot be played.
    private func play(file name: String) -> Bool {
        guard let url = bundle.url(forResource: name, withExtension: "mp3"),
              let newPlayer = try? AVAudioPlayer(contentsOf: url) else { return false }
        newPlayer.prepareToPlay()
        player = newPlayer
        return newPlayer.play()
    }
}
