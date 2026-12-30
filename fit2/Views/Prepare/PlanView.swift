import SwiftUI

/// Today's exercises. Opens from Home, before the workout, and again after skipping an exercise.
struct PlanView: View {
    let today: TodayPlan
    let buttonTitle: String
    var onReturn: () -> Void = {}
    var onExplain: ((String) -> Void)?      // nil hides the buttons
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
            }
            .accessibilityElement(children: .combine)

            Spacer(minLength: 0)

            if exercise.canReturn {
                smallButton("عُد إليه", label: "عُد إلى \(exercise.name)", action: onReturn)
            } else if let onExplain {
                smallButton("الشرح", label: "شرح \(exercise.name)") { onExplain(exercise.id) }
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
        case .here: Tag(text: "توقّفت هنا", symbol: "pause.fill", color: .white)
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

#Preview("في المنتصف، من الرئيسية") {
    let viewModel = HomeViewModel.preview(.inProgress)
    return NavigationStack {
        PlanView(today: viewModel.todayPlan, buttonTitle: viewModel.planButtonTitle, onExplain: { _ in }, onStart: {})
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
