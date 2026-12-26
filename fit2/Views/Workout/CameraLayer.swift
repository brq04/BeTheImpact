import SwiftUI

/// The live camera behind the workout, and the two things that listen to the workout:
/// - `WorkoutDetector` turns what the camera sees into the seven camera calls of `TrainingViewModel`
/// - `WatchMirror` sends the workout to the watch and takes the watch buttons back
struct CameraLayer: View {
    let viewModel: TrainingViewModel

    @StateObject private var detector = WorkoutDetector()
    @StateObject private var mirror = WatchMirror()
    #if DEBUG
    @AppStorage("showPoseDebug") private var showsDebug = false
    #endif

    var body: some View {
        ZStack {
            Color.black
            PoseFramePreview(camera: detector.camera, showsDebug: isDebug)
        }
        .ignoresSafeArea()
        .task { await detector.run(viewModel) }
        .task { await mirror.run(viewModel) }
    }

    private var isDebug: Bool {
        #if DEBUG
        showsDebug
        #else
        false
        #endif
    }
}

/// The camera picture, so a person next to the user can see what the phone sees.
/// It is never saved: each frame is replaced by the next one.
private struct PoseFramePreview: View {
    @ObservedObject var camera: PoseCamera
    let showsDebug: Bool

    var body: some View {
        ZStack {
            if let image = camera.frameImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            }
            if showsDebug {
                PoseOverlay(joints: camera.joints, videoAspect: camera.videoAspect)
            }
        }
        .overlay(alignment: .topLeading) {
            if showsDebug { DebugHUDView(camera: camera) }
        }
    }
}

#Preview { CameraLayer(viewModel: .preview(.counting)).appEnvironment() }
