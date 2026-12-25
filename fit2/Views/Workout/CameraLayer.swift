import SwiftUI

/// The live camera behind the workout. For now it is a placeholder with a demo counter.
///
/// This is the only file to change when the team's `PoseCamera` is merged:
/// - `viewModel.exercise.id` is the same as `ExerciseDefinition.id`
/// - `viewModel.onGuideStart` → `select(_:)`, `restartSetup()`, and `start()` the first time
/// - `lastCue` while `isSettingUp` → `guidePosition(_:)`
/// - `isSettingUp` became `false` → `positionReady()`
/// - `engine.reps` grew → `countRep()`
/// - `engine.incompleteReps` grew → `rejectRep(fix:)`
/// - the body is lost, then seen again → `loseBody(_:)`, then `findBody()`
/// - `voiceAvailable` → `isVoiceAvailable`, and `isCoachMuted` → `setMuted(_:)`
struct CameraLayer: View {
    let viewModel: TrainingViewModel

    var body: some View {
        ZStack {
            Color.black
            VStack(spacing: 12) {
                Image(systemName: "figure.strengthtraining.functional")
                    .font(.largeTitle)
                    .imageScale(.large)
                Text("العدّ هنا تجريبي. الكاميرا لم توصل بعد.")
                    .font(.footnote)
            }
            .foregroundStyle(.secondary)
        }
        .ignoresSafeArea()
        .task { await DemoDetector.run(viewModel) }
    }
}

#Preview { CameraLayer(viewModel: .preview(.counting)).appEnvironment() }
