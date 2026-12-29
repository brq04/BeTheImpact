import Foundation

/// منطق شاشة اختيار المستوى (ViewModel)
@MainActor
@Observable
final class LevelViewModel {
    // حالة التقدّم
    let currentStep: Int
    let totalSteps: Int

    // الاختيار الحالي
    private(set) var selectedLevel: FitnessLevel = .beginner

    private let sound: SoundPlaying
    private let onNext: (FitnessLevel) -> Void
    private let onBack: () -> Void
    private let onAccessibility: () -> Void

    init(
        currentStep: Int = 1,
        totalSteps: Int = 4,
        sound: SoundPlaying = SoundPlayer.shared,
        onNext: @escaping (FitnessLevel) -> Void = { _ in },
        onBack: @escaping () -> Void = {},
        onAccessibility: @escaping () -> Void = {}
    ) {
        self.currentStep = currentStep
        self.totalSteps = totalSteps
        self.sound = sound
        self.onNext = onNext
        self.onBack = onBack
        self.onAccessibility = onAccessibility
    }

    func select(_ level: FitnessLevel) {
        selectedLevel = level
        sound.playTap()
    }

    func nextTapped() {
        sound.playTap()
        onNext(selectedLevel)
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
