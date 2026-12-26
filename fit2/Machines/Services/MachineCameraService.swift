@preconcurrency import AVFoundation
import CoreImage
import UIKit

/// The back camera. It hands over compressed frames, only when the owner asks for one.
final class MachineCameraService: NSObject, @preconcurrency AVCaptureVideoDataOutputSampleBufferDelegate {
    let session = AVCaptureSession()

    /// Asked for every camera frame. Answer false to skip it without any work.
    var wantsFrame: () -> Bool = { false }
    var onFrame: (MachineFrame) -> Void = { _ in }

    private let sessionQueue = DispatchQueue(label: "machines.camera")
    private let imageContext = CIContext()
    private var isConfigured = false

    func requestAccess() async -> Bool {
        await AVCaptureDevice.requestAccess(for: .video)
    }

    /// Sets the camera up the first time. Returns false when there is no usable back camera.
    func configureIfNeeded() -> Bool {
        if isConfigured { return true }
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: camera) else { return false }
        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: .main)

        session.beginConfiguration()
        defer { session.commitConfiguration() }
        session.sessionPreset = .vga640x480
        guard session.canAddInput(input), session.canAddOutput(output) else { return false }
        session.addInput(input)
        session.addOutput(output)
        if let connection = output.connection(with: .video), connection.isVideoRotationAngleSupported(90) {
            connection.videoRotationAngle = 90
        }
        isConfigured = true
        return true
    }

    func start() {
        UIApplication.shared.isIdleTimerDisabled = true
        let session = self.session
        sessionQueue.async { session.startRunning() }
    }

    func stop() {
        UIApplication.shared.isIdleTimerDisabled = false
        let session = self.session
        sessionQueue.async { session.stopRunning() }
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        guard wantsFrame(),
              let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let ciImage = CIImage(cvPixelBuffer: buffer)
        guard let cgImage = imageContext.createCGImage(ciImage, from: ciImage.extent),
              let jpeg = UIImage(cgImage: cgImage).jpegData(compressionQuality: 0.7) else { return }
        onFrame(MachineFrame(jpeg: jpeg, width: Double(cgImage.width), height: Double(cgImage.height)))
    }
}
