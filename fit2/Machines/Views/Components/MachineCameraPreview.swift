import AVFoundation
import SwiftUI

final class MachineCameraPreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
}

/// Live picture of the back camera.
struct MachineCameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> MachineCameraPreviewView {
        let view = MachineCameraPreviewView()
        if let layer = view.layer as? AVCaptureVideoPreviewLayer {
            layer.session = session
            layer.videoGravity = .resizeAspectFill
        }
        return view
    }

    func updateUIView(_ uiView: MachineCameraPreviewView, context: Context) {}
}
