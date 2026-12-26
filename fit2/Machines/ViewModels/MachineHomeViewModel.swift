import Observation

/// First screen: explains the feature and opens the camera.
@Observable
final class MachineHomeViewModel {
    /// Set by the flow, which decides what "open the camera" means.
    var onOpenCamera: () -> Void = {}

    private let speaker: MachineSpeaking

    init(speaker: MachineSpeaking = MachineSpeaker.shared) {
        self.speaker = speaker
    }

    func openCameraTapped() {
        onOpenCamera()
    }

    func screenHelpTapped() {
        speaker.speak(MachineText.homeHelp)
    }
}
