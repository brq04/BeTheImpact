import SwiftUI

/// Today's plan after skipping an exercise: go back to it, or continue with the next one.
struct SkippedView: View {
    let plan: WorkoutPlan
    let continueTitle: String
    let onReturn: () -> Void
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                exercises
            }
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            AppButton(title: continueTitle, action: onContinue)
                .padding()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(plan.name)
                    .font(.largeTitle.weight(.heavy))
                Text(plan.detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)

            HStack(spacing: 8) {
                ForEach(plan.muscles, id: \.self) { muscle in
                    Text(muscle)
                        .font(.footnote.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(.secondaryFill), in: .capsule)
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    private var exercises: some View {
        VStack(spacing: 0) {
            ForEach(Array(plan.exercises.enumerated()), id: \.offset) { index, exercise in
                if index > 0 {
                    Divider()
                }
                row(number: index + 1, exercise: exercise)
            }
        }
        .background(Color(.cardBackground), in: .rect(cornerRadius: 22))
    }

    private func row(number: Int, exercise: PlanExercise) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(number.arabic)
                .font(.headline)
                .monospacedDigit()
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Text(exercise.name)
                        .font(.headline)
                    if let tag = tag(for: exercise.status) {
                        Text(tag.text)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(tag.color)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(tag.color.opacity(0.16), in: .capsule)
                    }
                }
                Text(exercise.detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)

            Spacer(minLength: 0)

            if exercise.status == .skipped {
                Button("عُد إليه", action: onReturn)
                    .font(.subheadline.weight(.semibold))
            }
        }
        .padding()
    }

    private func tag(for status: PlanExercise.Status) -> (text: String, color: Color)? {
        switch status {
        case .skipped: return ("تخطّيته", Color(.warmAmber))
        case .next: return ("التالي", Color.brand)
        case .upcoming: return nil
        }
    }
}

#Preview {
    let viewModel = WorkoutViewModel.preview(.skipped)
    return SkippedView(plan: viewModel.plan, continueTitle: viewModel.continueTitle,
                       onReturn: {}, onContinue: {})
        .appEnvironment()
}
