import UIKit

/// Phone vibration for the machines feature (kept apart so it can be faked in tests).
protocol MachineHaptics {
    /// One pulse while searching. Stronger when the machine is closer to the middle (0 to 1).
    func pulse(intensity: Double)
    /// The machine was recognised.
    func recognised()
    /// One counted rep.
    func repCounted()
}

final class SystemMachineHaptics: MachineHaptics {
    private let impact = UIImpactFeedbackGenerator(style: .medium)

    func pulse(intensity: Double) {
        impact.impactOccurred(intensity: CGFloat(intensity))
    }

    func recognised() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    func repCounted() {
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
    }
}
