import SwiftUI

struct ContentView: View {
    @StateObject private var camera = PoseCamera()

    var body: some View {
        ZStack {
            Color.black

            if let image = camera.frameImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            }

            PoseOverlay(joints: camera.joints, videoAspect: camera.videoAspect)
        }
        .overlay(alignment: .topLeading) { hud }
        .overlay(alignment: .topTrailing) { buttons }
        .overlay(alignment: .bottom) { exercisePicker }
        .ignoresSafeArea()
        .onAppear { camera.start() }
    }

    private var buttons: some View {
        VStack(spacing: 10) {
            Button {
                camera.setMuted(!camera.isMuted)
            } label: {
                Image(systemName: camera.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                    .font(.title3)
                    .foregroundColor(.white)
                    .padding(12)
                    .background(.black.opacity(0.6), in: Circle())
            }
            Button {
                camera.restartSetup()
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.title3)
                    .foregroundColor(.white)
                    .padding(12)
                    .background(.black.opacity(0.6), in: Circle())
            }
            if ExerciseIntroPlayer.hasIntro(for: camera.exercise) {
                Button {
                    camera.replayIntro()
                } label: {
                    Image(systemName: "questionmark.bubble.fill")
                        .font(.title3)
                        .foregroundColor(.white)
                        .padding(12)
                        .background(.black.opacity(0.6), in: Circle())
                }
                .accessibilityLabel("أعد شرح التمرين")
            }
        }
        .padding(.trailing, 16)
        .padding(.top, 60)
    }

    private var exercisePicker: some View {
        Picker("Exercise", selection: Binding(
            get: { camera.exercise },
            set: { camera.select($0) }
        )) {
            ForEach(Exercise.allCases) { Text($0.rawValue).tag($0) }
        }
        .pickerStyle(.menu)
        .tint(.white)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.black.opacity(0.6), in: Capsule())
        .padding(.bottom, 40)
    }

    private func fmt(_ v: Double?) -> String {
        v.map { String(format: "%.2f", $0) } ?? "-"
    }

    private var hud: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(String(format: "FPS %.1f | %.1f ms", camera.fps, camera.latencyMs))
                .foregroundColor(.white)
            Text("\(camera.exercise.rawValue) | camera: \(ExerciseLibrary.definition(for: camera.exercise).view.rawValue) view")
                .foregroundColor(.white).bold()

            // Setup guidance
            Text("SETUP: \(camera.isSettingUp ? "active" : "done") | \(camera.setup.issue.map { "\($0)" } ?? "ready")")
                .foregroundColor(.mint).bold()
            Text("size \(fmt(camera.setup.size)) | x \(fmt(camera.setup.centerX)) | ratio \(fmt(camera.setup.shoulderRatio))")
                .foregroundColor(.mint)
            Text(camera.setup.detail).foregroundColor(.mint)
            // Existing analyzers (squat and curl only)
            switch camera.exercise {
            case .squat:
                Text("OLD  Reps: \(camera.squat.reps) | \(camera.squat.phase.rawValue)")
                    .foregroundColor(.white).bold()
                if let k = camera.squat.kneeAngle {
                    Text(String(format: "Knee %.0f°", k)).foregroundColor(.white)
                }
                if let m = camera.squat.message {
                    Text(m).foregroundColor(.yellow)
                }
            case .curl:
                Text("OLD  Reps: \(camera.curl.reps) | \(camera.curl.phase.rawValue)")
                    .foregroundColor(.white).bold()
                if let e = camera.curl.elbowAngle {
                    Text(String(format: "Elbow %.0f°", e)).foregroundColor(.white)
                }
                if let m = camera.curl.message {
                    Text(m).foregroundColor(.yellow)
                }
            default:
                EmptyView()
            }

            // Generic engine (all exercises)
            Text("ENGINE  Reps: \(camera.engine.reps) | \(camera.engine.phase.rawValue)")
                .foregroundColor(.cyan).bold()
            if let s = camera.engine.signal {
                Text(String(format: "Signal %.0f°", s)).foregroundColor(.cyan)
            }
            ForEach(camera.engine.measurements.sorted(by: { $0.key < $1.key }), id: \.key) { item in
                Text(String(format: "%@ %.0f°", item.key, item.value)).foregroundColor(.cyan)
            }
            if let m = camera.engine.message {
                Text(m).foregroundColor(.orange)
            }

            // Audio
            if !camera.voiceAvailable {
                Text("Arabic voice not installed").foregroundColor(.red).bold()
            } else if !camera.lastCue.isEmpty {
                Text("Voice: \(camera.lastCue)").foregroundColor(.green)
            }

            if let w = camera.warning {
                Text("WARNING: \(w)").foregroundColor(.red).bold()
            }
        }
        .font(.footnote)
        .padding(8)
        .background(.black.opacity(0.5))
        .padding(.horizontal, 8)
        .padding(.top, 60)   // keeps the stats below the clock/notch
    }
}
