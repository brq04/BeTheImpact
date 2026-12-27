import SwiftUI

/// The start and the end of the movement. Decoration only: the steps under it say the same.
struct ExercisePoses: View {
    let picture: ExercisePicture

    private var isWide: Bool { picture.shape == .wide }

    var body: some View {
        layout {
            pose(picture.start, caption: "البداية")
            Image(systemName: isWide ? "arrow.down" : "arrow.forward")
                .font(.title2.weight(.bold))
                .foregroundStyle(Color.brand)
            pose(picture.end, caption: "النهاية")
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background { StudioBackground() }
        .clipShape(.rect(cornerRadius: .cardCorner))
        .accessibilityHidden(true)
    }

    private var layout: AnyLayout {
        isWide ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
    }

    /// Both pictures have the same height in Assets, so the person keeps the same size.
    private func pose(_ name: String, caption: LocalizedStringKey) -> some View {
        VStack(spacing: 8) {
            Image(name)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: isWide ? 120 : 220)
            Text(caption)
                .font(.headline)
        }
    }
}

#Preview("سكوات") { ExercisePoses(picture: TrainingExercise.squat.picture).padding().appEnvironment() }
#Preview("ضغط") { ExercisePoses(picture: TrainingExercise.pushUp.picture).padding().appEnvironment() }
#Preview("أكتاف") { ExercisePoses(picture: TrainingExercise.shoulderPress.picture).padding().appEnvironment() }
