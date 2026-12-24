import AVFoundation

enum CameraAccess {
    /// `true` when the user said no to the camera, or the device does not allow it.
    static var isDenied: Bool {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        return status == .denied || status == .restricted
    }
}
