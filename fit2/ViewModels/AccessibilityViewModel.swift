import Observation

/// منطق شاشة إعدادات الوصول (ViewModel)
@MainActor
@Observable
final class AccessibilityViewModel {
    /// الإعدادات الحالية (الـ View تربط التبديلات فيها مباشرة)
    var settings = AccessibilitySettings.load()

    private let sound: SoundPlaying
    private let onDone: () -> Void
    private let onBack: () -> Void

    init(
        sound: SoundPlaying = SoundPlayer.shared,
        onDone: @escaping () -> Void = {},
        onBack: @escaping () -> Void = {}
    ) {
        self.sound = sound
        self.onDone = onDone
        self.onBack = onBack
    }

    func saveSettings() {
        settings.save()
    }

    /// "تم"
    func doneTapped() {
        sound.playTap()
        onDone()
    }

    func backTapped() {
        sound.playTap()
        onBack()
    }
}
