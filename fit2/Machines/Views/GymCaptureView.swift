import SwiftUI
import Combine
import UIKit
import CoreImage
import CoreText
@preconcurrency import CoreML
@preconcurrency import Vision
@preconcurrency import AVFoundation

final class GymPreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
}

struct GymCameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> GymPreviewView {
        let view = GymPreviewView()
        if let layer = view.layer as? AVCaptureVideoPreviewLayer {
            layer.session = session
            layer.videoGravity = .resizeAspectFill
        }
        return view
    }

    func updateUIView(_ uiView: GymPreviewView, context: Context) {}
}

struct CaptureView: View {
    @StateObject private var detector = GymDetector()
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    let close: () -> Void
    let found: (Machine, GymCertainty) -> Void

    init(close: @escaping () -> Void, found: @escaping (Machine, GymCertainty) -> Void) {
        self.close = close
        self.found = found
    }

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                RoundButton(symbol: "xmark", label: "إغلاق", action: close)
                Spacer()
            }

            Text(detector.hint)
                .font(.title3.weight(.bold))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 56)

            GymCameraPreview(session: detector.session)
                .clipShape(.rect(cornerRadius: .cardCorner))
                .overlay(FrameCorners().stroke(Color.brand,
                                               style: StrokeStyle(lineWidth: 4, lineCap: .round)))
                .contentShape(Rectangle())
                .onTapGesture { detector.captureNow() }
                .accessibilityElement()
                .accessibilityLabel("خمّن الجهاز من شكله")
                .accessibilityHint("أقرا اسم الجهاز من نفسي أول ما أشوفه")
                .accessibilityAddTraits(.isButton)

            if !typeSize.isAccessibilitySize {
                Text("أقرا لك الاسم المكتوب أول ما أشوفه.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }

            // نفس وظيفة لمس الكاميرا، فما يتكرر على VoiceOver
            Button { detector.captureNow() } label: {
                Circle()
                    .fill(.white)
                    .frame(width: 72, height: 72)
                    .padding(6)
                    .overlay(Circle().stroke(.white, lineWidth: 3))
            }
            .accessibilityHidden(true)
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .accessibilityAction(.magicTap) { detector.captureNow() }
        .accessibilityAction(.escape, close)
        .task { await detector.start() }
        .onDisappear { detector.stop() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { detector.stop() }
            if phase == .active { Task { await detector.start() } }
        }
        .onReceive(detector.$machine) { machine in
            if let machine { found(machine, detector.certainty) }
        }
    }
}
