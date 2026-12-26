import Observation
import UIKit

/// One-time sheet to paste the private Roboflow key. It is saved on this phone only.
@Observable
final class MachineKeySetupViewModel {
    var key = ""
    private(set) var message = MachineText.keyHint

    /// The public key starts like this. Only the private one works for requests.
    private let publicKeyPrefix = "rf_6FlIEFcZ4jRheNjeQOGymRl9cOB2"

    private let keyStore: MachineKeyStoring
    private let speaker: MachineSpeaking
    private let onSaved: () -> Void

    init(
        keyStore: MachineKeyStoring = KeychainMachineKeyStore(),
        speaker: MachineSpeaking = MachineSpeaker.shared,
        onSaved: @escaping () -> Void = {}
    ) {
        self.keyStore = keyStore
        self.speaker = speaker
        self.onSaved = onSaved
    }

    func pasteTapped() {
        key = UIPasteboard.general.string ?? ""
    }

    func saveTapped() {
        let clean = key.trimmingCharacters(in: .whitespacesAndNewlines)
        if clean.isEmpty {
            message = MachineText.keyEmpty
        } else if clean.hasPrefix(publicKeyPrefix) {
            message = MachineText.keyIsPublic
        } else if keyStore.save(clean) {
            onSaved()
            return
        } else {
            message = MachineText.keySaveFailed
        }
        speaker.announce(message)
    }
}
