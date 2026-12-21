import SwiftUI

struct ContentView: View {
    @StateObject private var camera = PoseCamera()
    @ObservedObject private var session = WorkoutSessionController.shared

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
        .overlay(alignment: .bottom) {
            VStack(spacing: 12) {
                sessionControls
                exercisePicker
            }
            .padding(.bottom, 40)
        }
        .ignoresSafeArea()
        .onAppear {
            camera.start()
            WatchBridge.shared.attach(camera)
        }
    }

    /// حالة الجلسة وأزرارها (نفس أزرار الساعة)
    private var sessionControls: some View {
        let s = session.snapshot
        let status: String
        switch s.phase {
        case .ready: status = "جاهز · \(s.totalSets) مجموعات × \(s.repsPerSet)"
        case .counting: status = "المجموعة \(s.set)/\(s.totalSets) · \(s.reps) من \(s.repsPerSet)"
        case .rest: status = "راحة · بعدها المجموعة \(min(s.set + 1, s.totalSets))"
        case .paused: status = "متوقف · \(s.reps) من \(s.repsPerSet)"
        case .done: status = "خلصت · \(s.goodReps) من \(s.totalTarget) صحيحة"
        }

        return VStack(spacing: 8) {
            Text(status)
                .font(.headline)
                .foregroundStyle(.white)
            HStack(spacing: 10) {
                switch s.phase {
                case .ready:
                    sessionButton("ابدأ", .start, primary: true)
                case .counting:
                    sessionButton("وقّف", .pause)
                case .rest:
                    sessionButton("تخطّي الراحة", .skipRest)
                case .paused:
                    sessionButton("كمّل", .resume, primary: true)
                    sessionButton("إنهاء", .end)
                case .done:
                    sessionButton("تم", .finish, primary: true)
                }
            }
        }
        .padding(12)
        .background(.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 16))
        .environment(\.layoutDirection, .rightToLeft)
    }

    private func sessionButton(_ title: String, _ command: WatchCommand, primary: Bool = false) -> some View {
        Button(title) { session.handle(command) }
            .font(.headline)
            .foregroundStyle(primary ? Color.black : Color.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(primary ? Color.orange : Color.white.opacity(0.2), in: Capsule())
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
    }

    private var hud: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(String(format: "FPS %.1f | %.1f ms", camera.fps, camera.latencyMs))
                .foregroundColor(.white)
            Text("\(camera.exercise.rawValue) | camera: \(ExerciseLibrary.definition(for: camera.exercise).view.rawValue) view")
                .foregroundColor(.white).bold()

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
            Text(camera.engine.side).foregroundColor(.cyan)
            if let s = camera.engine.signal {
                Text(String(format: "Signal %.0f°", s)).foregroundColor(.cyan)
            }
            ForEach(camera.engine.measurements.sorted(by: { $0.key < $1.key }), id: \.key) { item in
                Text(String(format: "%@ %.0f°", item.key, item.value)).foregroundColor(.cyan)
            }
            if let m = camera.engine.message {
                Text(m).foregroundColor(.orange)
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
