import AVFoundation
import Observation

/// منطق شاشة طلب الكاميرا (ViewModel)
@MainActor
@Observable
final class CameraPermissionViewModel {
    let currentStep: Int
    let totalSteps: Int

    /// هل البث الحي شغّال؟
    private(set) var isCameraOn = false

    /// جلسة البث التي تعرضها الشاشة
    var session: AVCaptureSession { camera.session }

    private let camera: CameraProviding
    private let sound: SoundPlaying
    private let onContinue: () -> Void
    private let onBack: () -> Void
    private let onAccessibility: () -> Void

    init(
        currentStep: Int = 3,
        totalSteps: Int = 4,
        camera: CameraProviding = CameraService.shared,
        sound: SoundPlaying = SoundPlayer.shared,
        onContinue: @escaping () -> Void = {},
        onBack: @escaping () -> Void = {},
        onAccessibility: @escaping () -> Void = {}
    ) {
        self.currentStep = currentStep
        self.totalSteps = totalSteps
        self.camera = camera
        self.sound = sound
        self.onContinue = onContinue
        self.onBack = onBack
        self.onAccessibility = onAccessibility
    }

    /// لو الإذن ممنوح من قبل، نشغّل البث مباشرة
    func onAppear() {
        guard camera.isAuthorized else { return }
        camera.start()
        isCameraOn = true
    }

    /// نوقف الكاميرا عند مغادرة الشاشة
    func onDisappear() {
        camera.stop()
    }

    /// "اسمح بالكاميرا": لو وافق يبدأ البث، ولو رفض نكمل بدونها
    func allowTapped() {
        sound.playTap()
        Task {
            if await camera.requestAccess() {
                camera.start()
                isCameraOn = true
            } else {
                onContinue()
            }
        }
    }

    /// "متابعة" بعد ما شاف نفسه، أو "ليس الآن"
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
