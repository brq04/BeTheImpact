import Foundation
import Observation

/// Counts ten reps out loud, one every few seconds. It counts by time, it does not sense movement.
@Observable
final class MachineRepCounterViewModel {
    let machineName: String
    private(set) var count = 0

    let words = MachineText.counterWords
    let secondsPerRep = 4.0

    private let speaker: MachineSpeaking
    private let haptics: MachineHaptics

    init(
        machineName: String,
        speaker: MachineSpeaking = MachineSpeaker.shared,
        haptics: MachineHaptics = SystemMachineHaptics()
    ) {
        self.machineName = machineName
        self.speaker = speaker
        self.haptics = haptics
    }

    var isFinished: Bool { count == words.count }

    var accessibilityCount: String { "العدة \(count) من \(words.count)" }

    /// Runs until the set is done, or until the screen goes away and cancels it.
    func run() async {
        speaker.speak(MachineText.counterIntro)
        do {
            try await Task.sleep(for: .seconds(8))
            for index in words.indices {
                count = index + 1
                haptics.repCounted()
                speaker.speak(words[index])
                try await Task.sleep(for: .seconds(secondsPerRep))
            }
            speaker.speak(MachineText.counterDone)
        } catch {
            // The screen was closed in the middle of the set.
        }
    }

    func stop() {
        speaker.stop()
    }
}
