import Observation

/// Third screen: tells the user what the machine is and how to use it.
@Observable
final class MachineDetailViewModel {
    let machine: Machine

    /// The rep counter is on screen.
    var isTraining = false
    private(set) var isGuidePlaying = false

    private let voice: MachineVoicePlaying
    private let speaker: MachineSpeaking
    private let onBack: () -> Void
    private let onOpenCamera: () -> Void
    private var didPlayIntro = false

    init(
        machine: Machine,
        voice: MachineVoicePlaying = MachineVoicePlayer.shared,
        speaker: MachineSpeaking = MachineSpeaker.shared,
        onBack: @escaping () -> Void = {},
        onOpenCamera: @escaping () -> Void = {}
    ) {
        self.machine = machine
        self.voice = voice
        self.speaker = speaker
        self.onBack = onBack
        self.onOpenCamera = onOpenCamera
    }

    /// Plays the recorded intro once, however many times the screen reappears.
    func appeared() {
        guard !didPlayIntro else { return }
        didPlayIntro = true
        voice.playIntro(of: machine)
    }

    /// "اسمع الشرح": starts the full explanation, and a second tap stops it.
    func toggleGuide() {
        if isGuidePlaying && voice.isPlaying {
            voice.stop()
            isGuidePlaying = false
        } else {
            voice.playGuide(of: machine)
            isGuidePlaying = true
        }
    }

    func startTraining() {
        voice.stop()
        isGuidePlaying = false
        isTraining = true
    }

    func screenHelpTapped() {
        speaker.speak(MachineText.detailHelp(for: machine))
    }

    func backTapped() {
        onBack()
    }

    func openCameraTapped() {
        onOpenCamera()
    }
}
