import SwiftUI

/// Today's exercises. Opens before the workout, and again after skipping an exercise.
struct PlanView: View {
    let today: TodayPlan
    let buttonTitle: String
    let buttonSymbol: String
    var onReturn: () -> Void = {}
    var onExplain: ((String) -> Void)?      // nil hides the buttons
    let onStart: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                header
                exercises
            }
            .padding()
        }
        .navigationTitle("تمرين اليوم")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            AppButton(title: buttonTitle, symbol: buttonSymbol, action: onStart)
                .padding()
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text(today.plan.title)
                    .font(.title2.weight(.bold))
                Text(today.plan.detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(today.plan.muscles.map(\.name).joined(separator: " · "))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.brand)
            }
            .accessibilityElement(children: .combine)

            Spacer(minLength: 8)

            if !dynamicTypeSize.isAccessibilitySize {
                BodyPair(muscles: today.plan.muscles)
                    .frame(height: 150)
            }
        }
        .padding()
        .background(Color(.cardBackground), in: .rect(cornerRadius: 28))
    }

    private var exercises: some View {
        VStack(spacing: 0) {
            ForEach(Array(today.exercises.enumerated()), id: \.element.id) { index, exercise in
                if index > 0 {
                    Divider()
                }
                row(number: index + 1, exercise: exercise)
            }
        }
        .background(Color(.cardBackground), in: .rect(cornerRadius: 22))
    }

    private func row(number: Int, exercise: PlanExercise) -> some View {
        rowLayout {
            Text(number.arabic)
                .font(.headline)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name)
                    .font(.headline)
                Text(exercise.detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let tag = tag(for: exercise.status) {
                    Text(tag.text)
                        .font(.caption.weight(.semibold))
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
        .padding()
    }

    /// Side by side normally. Stacked when the user picks an accessibility text size.
    private var rowLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
    }

    private func smallButton(_ title: String, label: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.subheadline.weight(.semibold))
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .accessibilityLabel(label)
    }

    private func tag(for status: PlanExercise.Status) -> (text: String, color: Color)? {
        switch status {
        case .done: return ("أنجزته", Color(.successGreen))
        case .skipped: return ("تخطّيته", Color(.warmAmber))
        case .next: return ("التالي", Color(.successGreen))
        case .upcoming: return nil
        }
    }
}

#Preview("قبل التمرين") {
    NavigationStack {
        PlanView(today: WorkoutViewModel().todayPlan, buttonTitle: "التالي: خذ موضعك", buttonSymbol: "arrow.forward",
                 onExplain: { _ in }, onStart: {})
    }
    .appEnvironment()
}

#Preview("بعد التخطي") {
    let viewModel = WorkoutViewModel.preview(.skipped)
    return NavigationStack {
        PlanView(today: viewModel.todayPlan, buttonTitle: viewModel.continueTitle, buttonSymbol: "play.fill", onStart: {})
    }
    .appEnvironment()
}
