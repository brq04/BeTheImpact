import SwiftUI

/// The start and the end of the movement, side by side. Decoration only: the steps under it say the same.
struct ExercisePoses: View {
    let picture: ExercisePicture

    private var isWide: Bool { picture.shape == .wide }

    var body: some View {
        layout {
            pose(picture.start)
            pose(picture.end)
        }
        .frame(maxWidth: .infinity)
        .padding(.top)
        .padding(.horizontal)
        .background { StudioBackground() }
        .clipShape(.rect(cornerRadius: .cardCorner))
        .accessibilityHidden(true)
    }

    private var layout: AnyLayout {
        isWide ? AnyLayout(VStackLayout(spacing: 4)) : AnyLayout(HStackLayout(alignment: .bottom, spacing: 24))
    }

    /// Both pictures of an exercise have the same scale in Assets, so the person keeps the same size.
    private func pose(_ name: String) -> some View {
        ExerciseImage(name: name)
            .scaledToFit()
            .frame(height: isWide ? 110 : 210, alignment: .bottom)
    }
}

#Preview("سكوات") { ExercisePoses(picture: TrainingExercise.squat.picture).padding().appEnvironment() }
#Preview("ضغط") { ExercisePoses(picture: TrainingExercise.pushUp.picture).padding().appEnvironment() }
#Preview("ديدلفت") { ExercisePoses(picture: TrainingExercise.deadlift.picture).padding().appEnvironment() }
#Preview("أكتاف") { ExercisePoses(picture: TrainingExercise.shoulderPress.picture).padding().appEnvironment() }
