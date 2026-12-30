import SwiftUI

/// How to do the exercise: the start and the end of the movement, then the steps.
struct LearnView: View {
    let exercise: TrainingExercise
    var buttonTitle: String?        // nil says the exercise: "ابدأ سكوات"
    /// The recorded explanation plays as soon as the page opens. The workout screen says it itself, so it passes `false`.
    var playsExplanation = false   // تعديل: الشرح المسجّل يشتغل في الكاميرا بس، عشان ما يتداخل مع VoiceOver
    let onStart: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var explanation = ExerciseIntroPlayer()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if !dynamicTypeSize.isAccessibilitySize {
                    ExercisePoses(picture: exercise.picture)
                }
                header
                NumberedSteps(steps: exercise.steps)
            }
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            AppButton(verbatim: buttonTitle ?? String(localized: "ابدأ \(exercise.name)")) {
                explanation.stop()      // the workout starts with its own explanation
                onStart()
            }
            .padding()
        }
        .onAppear {
            guard playsExplanation, let engineExercise = ExerciseCorrection.exercise(withID: exercise.id) else { return }
            explanation.play(for: engineExercise, inAnyLanguage: true)
        }
        .onDisappear { explanation.stop() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(exercise.name)
                .font(.title.weight(.heavy))
                .spokenLabel(exercise.name)  // تعديل: أسماء التمارين تنقال بالإنقليزي
                .accessibilityAddTraits(.isHeader)
            Text(exercise.musclesText)
                .font(.body.weight(.semibold))
                .foregroundStyle(.secondary)
                .accessibilityLabel("العضلات: \(exercise.musclesText).")
        }
    }
}

#Preview("قبل التمرين") {
    NavigationStack { LearnView(exercise: .squat, onStart: {}) }
        .appEnvironment()
}

#Preview("من تمريني") {
    NavigationStack { LearnView(exercise: .deadlift, buttonTitle: "ابدأ التمرين", onStart: {}) }
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    NavigationStack { LearnView(exercise: .pushUp, onStart: {}) }
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
