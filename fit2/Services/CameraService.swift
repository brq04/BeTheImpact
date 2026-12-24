import AVFoundation

/// الكاميرا: الإذن، وجلسة البث (يسهّل الاختبار بنسخة وهمية)
@MainActor
protocol CameraProviding {
    var session: AVCaptureSession { get }
    var isAuthorized: Bool { get }
    /// يرجع true لو سمح المستخدم
    func requestAccess() async -> Bool
    func start()
    func stop()
}

/// يدير إذن الكاميرا وجلسة البث
final class CameraService: CameraProviding {
    /// نسخة وحدة، لتتشارك الشاشات نفس جلسة الكاميرا
    static let shared = CameraService()

    let session = AVCaptureSession()
    private var isConfigured = false

    private init() {}

    var isAuthorized: Bool {
        AVCaptureDevice.authorizationStatus(for: .video) == .authorized
    }

    func requestAccess() async -> Bool {
        await AVCaptureDevice.requestAccess(for: .video)
    }

    func start() {
        guard isAuthorized else { return }
        configureIfNeeded()
        // startRunning يحجب الخيط، فنشغّله بعيدًا عن الخيط الرئيسي
        let session = session
        Task.detached { session.startRunning() }
    }

    func stop() {
        let session = session
        Task.detached { session.stopRunning() }
    }

    /// يوصل الكاميرا الأمامية بالجلسة (مرة وحدة فقط)
    private func configureIfNeeded() {
        guard !isConfigured,
              let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input)
        else { return }
        session.addInput(input)
        isConfigured = true
    }
}
