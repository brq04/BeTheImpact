import Observation

/// منطق شاشة مقدمة التجربة (ViewModel)
@MainActor
@Observable
final class TrialIntroViewModel {
    let currentStep: Int
    let totalSteps: Int

    /// عدد العدّات في التجربة
    let repCount = 3

    private let sound: SoundPlaying
    private let onStart: () -> Void
    private let onSkip: () -> Void
    private let onBack: () -> Void
    private let onAccessibility: () -> Void

    init(
        currentStep: Int = 4,
        totalSteps: Int = 4,
        sound: SoundPlaying = SoundPlayer.shared,
        onStart: @escaping () -> Void = {},
        onSkip: @escaping () -> Void = {},
        onBack: @escaping () -> Void = {},
        onAccessibility: @escaping () -> Void = {}
    ) {
        self.currentStep = currentStep
        self.totalSteps = totalSteps
        self.sound = sound
        self.onStart = onStart
        self.onSkip = onSkip
        self.onBack = onBack
        self.onAccessibility = onAccessibility
    }

    func startTapped() {
        sound.playTap()
        onStart()
    }

    func skipTapped() {
        sound.playTap()
        onSkip()
    }

    func backTapped() {
        sound.playTap()
        onBack()
    }

    func accessibilityTapped() {
        sound.playTap()
        onAccessibility()
    }
}
