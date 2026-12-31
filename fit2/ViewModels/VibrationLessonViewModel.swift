import Foundation

/// منطق شاشة درس الاهتزاز (ViewModel)
@MainActor
@Observable
final class VibrationLessonViewModel {
    // حالة التقدّم
    let currentStep = 2
    let totalSteps = 3

    let patterns = HapticPattern.allCases

    /// تطبيق الساعة مقفل، فالشاشة تقول افتحه. الاهتزاز في الساعة فقط، والجوال ما يهتز أبدًا
    private(set) var needsWatchApp = false

    private let sound: SoundPlaying
    private let watch: WatchHapticSending
    private let onContinue: () -> Void
    private let onBack: () -> Void
    private let onAccessibility: () -> Void

    init(
        sound: SoundPlaying = SoundPlayer.shared,
        watch: WatchHapticSending = WatchHapticSender.shared,
        onContinue: @escaping () -> Void = {},
        onBack: @escaping () -> Void = {},
        onAccessibility: @escaping () -> Void = {}
    ) {
        self.sound = sound
        self.watch = watch
        self.onContinue = onContinue
        self.onBack = onBack
        self.onAccessibility = onAccessibility
    }

    /// الساعة تعرض الدرس نفسه طول ما الشاشة مفتوحة
    func appeared() {
        watch.showLesson(true)
        needsWatchApp = !watch.isWatchAppOpen
    }

    func disappeared() { watch.showLesson(false) }

    /// "جرّب": يشغّل الاهتزاز الخاص بالنمط على الساعة
    func tryPattern(_ pattern: HapticPattern) {
        needsWatchApp = !watch.send(pattern)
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
