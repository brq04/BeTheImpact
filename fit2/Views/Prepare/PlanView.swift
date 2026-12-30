import SwiftUI

/// Today's exercises. Opens before the workout, and again after skipping an exercise.
struct PlanView: View {
    let today: TodayPlan
    let buttonTitle: String
    var onReturn: () -> Void = {}
    var onExplain: ((String) -> Void)?      // nil hides the buttons
    var editableIDs: Set<String>?           // the exercises whose sets and reps can change. nil: all of them
    var onChangeVolume: ((String, Int, Int) -> Void)?    // (exercise id, sets, reps). nil hides the button
    var onResetVolume: ((String) -> Void)?
    var onChoose: ((String) -> Void)?       // after skipping: start this exercise. nil hides the button

    @State private var editing: PlanExercise?
    let onStart: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("\(today.plan.title). \(today.plan.durationText)، \(today.plan.equipment).")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.78))
                    .padding(.bottom, 8)

                ForEach(today.exercises) { exercise in
                    row(exercise)
                    Divider()
                }

                Text("راحة \(RestTimer.standard.counted(.second)) بعد كل مجموعة.")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.78))
                    .padding(.top, 16)
            }
            .padding()
        }
        .navigationTitle("تمرين اليوم")
        .safeAreaInset(edge: .bottom) {
            AppButton(verbatim: buttonTitle, action: onStart)
                .padding()
        }
        .sheet(item: $editing) { exercise in
            VolumeEditorView(exercise: exercise,
                             onSave: { onChangeVolume?(exercise.id, $0, $1) },
                             onReset: { onResetVolume?(exercise.id) })
        }
    }

    private func row(_ exercise: PlanExercise) -> some View {
        AdaptiveStack {
            if !isLarge {
                ExerciseThumbnail(picture: exercise.picture)
                    .frame(width: 84, height: 72)
                    .overlay(alignment: .bottomTrailing) {
                        if let tag = tag(for: exercise.status) { badge(tag) }
                    }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name)
                    .font(.title3.weight(.heavy))
                numbers(of: exercise)
                if let tag = tag(for: exercise.status) {
                    Text(tag.text)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(tag.color)
                }
                if onChangeVolume != nil, editableIDs?.contains(exercise.id) ?? true,
                   exercise.progress == nil, exercise.status != .done {
                    Button("عدّل المجموعات والعدّات") { editing = exercise }
                        .font(.subheadline.weight(.bold))
                        .tint(.white)
                        .accessibilityLabel("عدّل مجموعات وعدّات \(exercise.name)")
                        .padding(.top, 4)
                }
            }
            .accessibilityElement(children: .combine)

            Spacer(minLength: 0)

            if exercise.canReturn {
                smallButton("عُد إليه", label: "عُد إلى \(exercise.name)", action: onReturn)
            } else if let onExplain {
                smallButton("الشرح", label: "شرح \(exercise.name)") { onExplain(exercise.id) }
            } else if exercise.canChoose, let onChoose {
                smallButton("ابدأه", label: "ابدأ \(exercise.name)") { onChoose(exercise.id) }
            }
        }
        .padding(.vertical, 14)
    }

    /// The sets above the reps, or how far the user got in the exercise they stopped.
    @ViewBuilder
    private func numbers(of exercise: PlanExercise) -> some View {
        Group {
            if let progress = exercise.progress {
                Text(progress)
            } else {
                Text(exercise.sets.counted(.set))
                Text(exercise.reps.counted(.rep))
            }
        }
        .font(.body.weight(.semibold))
        .foregroundStyle(.white.opacity(0.78))
    }

    /// The status again as a symbol, so it is noticed before it is read.
    private func badge(_ tag: Tag) -> some View {
        Image(systemName: tag.symbol)
            .font(.caption.weight(.heavy))
            .foregroundStyle(.black)
            .frame(width: 26, height: 26)
            .background(tag.color, in: .circle)
            .offset(x: 8, y: 8)
            .accessibilityHidden(true)
    }

    private func smallButton(_ title: LocalizedStringKey, label: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.body.weight(.bold))
            .buttonStyle(.bordered)
            .tint(Color.white)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .accessibilityLabel(label)
    }

    private struct Tag {
        let text: LocalizedStringKey
        let symbol: String
        let color: Color
    }

    private func tag(for status: PlanExercise.Status) -> Tag? {
        switch status {
        case .done: Tag(text: "أنجزته", symbol: "checkmark", color: Color(.softCream))
        case .skipped: Tag(text: "تخطّيته", symbol: "forward.end.fill", color: Color(.warmAmber))
        case .next: Tag(text: "التالي", symbol: "play.fill", color: .white)
        case .upcoming: nil
        }
    }
}

#Preview("قبل التمرين") {
    NavigationStack {
        PlanView(today: TrainingViewModel().todayPlan, buttonTitle: "التالي: شرح سكوات",
                 onExplain: { _ in }, onStart: {})
    }
    .appEnvironment()
}

#Preview("بعد التخطي") {
    let viewModel = TrainingViewModel.preview(.skipped)
    return NavigationStack {
        PlanView(today: viewModel.todayPlan, buttonTitle: viewModel.continueTitle, onStart: {})
    }
    .appEnvironment()
}

#Preview("خط كبير جدًا") {
    NavigationStack {
        PlanView(today: TrainingViewModel().todayPlan, buttonTitle: "التالي: شرح سكوات", onExplain: { _ in }, onStart: {})
    }
    .appEnvironment()
    .dynamicTypeSize(.accessibility3)
}
