import SwiftUI

/// How to do the exercise: the start and the end of the movement, then the steps.
struct LearnView: View {
    let exercise: TrainingExercise
    var onStart: (() -> Void)?      // nil when opened only to read

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                muscleNames
                ExercisePoses(picture: exercise.picture)
                NumberedSteps(steps: exercise.steps)
            }
            .padding()
        }
        .navigationTitle(exercise.name)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            if let onStart {
                AppButton(title: "فهمت، ابدأ التمرين", action: onStart)
                    .padding()
            }
        }
    }

    private var muscleNames: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { chips }
            VStack(alignment: .leading, spacing: 8) { chips }
        }
        .font(.footnote.weight(.semibold))
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("العضلات العاملة: \(exercise.musclesText)، و\(exercise.supportText)")
    }

    @ViewBuilder
    private var chips: some View {
        Text(exercise.musclesText)
            .foregroundStyle(.black)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.brand, in: .capsule)
        Text(exercise.supportText)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(.secondaryFill), in: .capsule)
    }
}

#Preview("قبل التمرين") {
    NavigationStack { LearnView(exercise: .squat, onStart: {}) }
        .appEnvironment()
}

#Preview("للقراءة فقط") {
    NavigationStack { LearnView(exercise: .shoulderPress) }
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    NavigationStack { LearnView(exercise: .pushUp, onStart: {}) }
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
