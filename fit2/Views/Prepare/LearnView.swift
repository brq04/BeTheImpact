import SwiftUI

/// How to do the exercise, and which muscles it works.
struct LearnView: View {
    let exercise: Exercise
    var onStart: (() -> Void)?      // nil when opened only to read

    @State private var side: BodySide

    init(exercise: Exercise, onStart: (() -> Void)? = nil) {
        self.exercise = exercise
        self.onStart = onStart
        // Opens on the side that shows the main muscle.
        let best = BodySide.allCases.first { side in
            exercise.muscles.first?.spots(on: side).isEmpty == false
        }
        _side = State(initialValue: best ?? .front)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                muscleNames

                BodyFigure(side: side, muscles: exercise.muscles + exercise.support)
                    .frame(height: 340)

                Picker("زاوية العرض", selection: $side) {
                    ForEach(BodySide.allCases) { side in
                        Text(side.title).tag(side)
                    }
                }
                .pickerStyle(.segmented)

                NumberedSteps(steps: exercise.steps)
            }
            .padding()
        }
        .navigationTitle(exercise.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let onStart {
                ToolbarItem(placement: .primaryAction) {
                    Button("تخطَّ", action: onStart)
                        .accessibilityLabel("تخطَّ الشرح")
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            if let onStart {
                AppButton(title: "فهمت، لنبدأ", action: onStart)
                    .padding()
            }
        }
    }

    private var muscleNames: some View {
        HStack(spacing: 8) {
            Text(exercise.musclesText)
                .foregroundStyle(.black)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.brand, in: .capsule)
            Text(exercise.supportText)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color(.secondaryFill), in: .capsule)
            Spacer(minLength: 0)
        }
        .font(.footnote.weight(.semibold))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("العضلات العاملة: \(exercise.musclesText)، و\(exercise.supportText)")
    }
}

#Preview("قبل التمرين") {
    NavigationStack { LearnView(exercise: .squat, onStart: {}) }
        .appEnvironment()
}

#Preview("للقراءة فقط") {
    NavigationStack { LearnView(exercise: .plank) }
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    NavigationStack { LearnView(exercise: .kneePushUp, onStart: {}) }
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
