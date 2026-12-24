import SwiftUI
import AVFoundation

/// يعرض بث الكاميرا الحي داخل SwiftUI
struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {}

    /// UIView طبقته الأساسية هي طبقة عرض الكاميرا نفسها
    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

        var previewLayer: AVCaptureVideoPreviewLayer {
            unsafeDowncast(layer, to: AVCaptureVideoPreviewLayer.self)
        }
    }
}
