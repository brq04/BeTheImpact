import Foundation

/// منطق شاشة درس الاهتزاز (ViewModel)
@MainActor
@Observable
final class VibrationLessonViewModel {
    // حالة التقدّم
    let currentStep = 2
    let totalSteps = 4

    let patterns = HapticPattern.allCases

    private let haptics: HapticPlaying
    private let sound: SoundPlaying
    private let onContinue: () -> Void
    private let onBack: () -> Void
    private let onAccessibility: () -> Void

    init(
        haptics: HapticPlaying = HapticPlayer.shared,
        sound: SoundPlaying = SoundPlayer.shared,
        onContinue: @escaping () -> Void = {},
        onBack: @escaping () -> Void = {},
        onAccessibility: @escaping () -> Void = {}
    ) {
        self.haptics = haptics
        self.sound = sound
        self.onContinue = onContinue
        self.onBack = onBack
        self.onAccessibility = onAccessibility
    }

    /// "جرّب": يشغّل الاهتزاز الخاص بالنمط
    func tryPattern(_ pattern: HapticPattern) {
        haptics.play(pattern)
    }

    /// "فهمت"
    func continueTapped() {
        sound.playTap()
        onContinue()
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
