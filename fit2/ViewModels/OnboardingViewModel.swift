import Foundation

/// منطق شاشة الترحيب (ViewModel)
@MainActor
@Observable
final class OnboardingViewModel {
    // تعديل: شلنا حالة الصفحات (pageCount و currentPage)، لأن نقاط الصفحات انشالت من الشاشة.

    private let sound: SoundPlaying
    private let onStart: () -> Void
    private let onAccessibility: () -> Void

    init(
        sound: SoundPlaying = SoundPlayer.shared,
        onStart: @escaping () -> Void = {},
        onAccessibility: @escaping () -> Void = {}
    ) {
        self.sound = sound
        self.onStart = onStart
        self.onAccessibility = onAccessibility
    }

    /// صوت ترحيب خفيف مع ظهور الشعلة
    func onAppear() async {
        try? await Task.sleep(for: .milliseconds(300))
        sound.playWelcome()
    }

    func startTapped() {
        sound.playTap()
        onStart()
    }

    func accessibilityTapped() {
        sound.playTap()
        onAccessibility()
    }
}
