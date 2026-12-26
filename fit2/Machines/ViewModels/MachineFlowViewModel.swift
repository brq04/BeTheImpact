import Observation

/// Which of the three machine screens is showing, and the logic of each one.
@Observable
final class MachineFlowViewModel {
    enum Screen: Equatable {
        case home
        case camera
        case detail
    }

    private(set) var screen: Screen = .home

    let home: MachineHomeViewModel
    private(set) var capture: MachineCaptureViewModel?
    private(set) var detail: MachineDetailViewModel?

    private let speaker: MachineSpeaking
    private let voice: MachineVoicePlaying

    init(
        speaker: MachineSpeaking = MachineSpeaker.shared,
        voice: MachineVoicePlaying = MachineVoicePlayer.shared
    ) {
        self.speaker = speaker
        self.voice = voice
        home = MachineHomeViewModel(speaker: speaker)
        home.onOpenCamera = { [weak self] in self?.showCamera() }
    }

    var isHome: Bool { screen == .home }

    func showHome() {
        stopAudio()
        capture = nil
        detail = nil
        screen = .home
    }

    func showCamera() {
        stopAudio()
        detail = nil
        capture = MachineCaptureViewModel(
            onFound: { [weak self] machine in self?.machineFound(machine) },
            onClose: { [weak self] in self?.showHome() }
        )
        screen = .camera
    }

    func machineFound(_ machine: Machine) {
        stopAudio()
        capture = nil
        detail = MachineDetailViewModel(
            machine: machine,
            onBack: { [weak self] in self?.showHome() },
            onOpenCamera: { [weak self] in self?.showCamera() }
        )
        screen = .detail
    }

    private func stopAudio() {
        voice.stop()
        speaker.stop()
    }
}
