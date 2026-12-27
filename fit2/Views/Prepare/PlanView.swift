import SwiftUI

/// Today's exercises. Opens before the workout, and again after skipping an exercise.
struct PlanView: View {
    let today: TodayPlan
    let buttonTitle: String
    let buttonSymbol: String
    var onReturn: () -> Void = {}
    var onExplain: ((String) -> Void)?      // nil hides the buttons
    let onStart: () -> Void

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
            AppButton(verbatim: buttonTitle, symbol: buttonSymbol, action: onStart)
                .padding()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(today.plan.title)
                .font(.title2.weight(.bold))
            Text("\(today.plan.detail) · \(today.plan.equipment)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(today.plan.muscles.map(\.name).joined(separator: " · "))
                .font(.subheadline.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .padding()
        .background(Color(.cardBackground), in: .rect(cornerRadius: .cardCorner))
    }

    private var exercises: some View {
        VStack(spacing: 0) {
            ForEach(today.exercises) { exercise in
                row(exercise)
            }
        }
        .background(Color(.cardBackground))
        .clipShape(.rect(cornerRadius: .cardCorner))
    }

    private func row(_ exercise: PlanExercise) -> some View {
        AdaptiveStack {
            ExerciseThumbnail(picture: exercise.picture)
                .frame(width: 84, height: 60)
                .overlay(alignment: .bottomTrailing) {
                    if let tag = tag(for: exercise.status) { badge(tag) }
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name)
                    .font(.headline)
                Text(exercise.detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let tag = tag(for: exercise.status) {
                    Text(tag.text)
                        .font(.footnote.weight(.semibold))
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
        .background(exercise.status == .next ? Color.brand.opacity(0.16) : Color.clear)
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
            .font(.subheadline.weight(.semibold))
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
        case .done: Tag(text: "أنجزته", symbol: "checkmark", color: Color(.successGreen))
        case .skipped: Tag(text: "تخطّيته", symbol: "forward.end.fill", color: Color(.warmAmber))
        case .next: Tag(text: "التالي", symbol: "play.fill", color: .brand)
        case .upcoming: nil
        }
    }
}

#Preview("قبل التمرين") {
    NavigationStack {
        PlanView(today: TrainingViewModel().todayPlan, buttonTitle: "التالي: شرح سكوات", buttonSymbol: "arrow.forward",
                 onExplain: { _ in }, onStart: {})
    }
    .appEnvironment()
}

#Preview("بعد التخطي") {
    let viewModel = TrainingViewModel.preview(.skipped)
    return NavigationStack {
        PlanView(today: viewModel.todayPlan, buttonTitle: viewModel.continueTitle, buttonSymbol: "play.fill", onStart: {})
    }
    .appEnvironment()
}
