import SwiftUI

/// What the user achieved, shown when the workout ends.
struct SummaryView: View {
    let summary: WorkoutSummary
    let headline: String
    let title: String
    let detail: String
    let footnote: String
    let selectedFeeling: Feeling?
    let onSelectFeeling: (Feeling) -> Void
    let onDone: () -> Void

    @ScaledMetric(relativeTo: .largeTitle) private var ringSize: CGFloat = 132

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                hero
                results
                feelings
            }
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            AppButton(title: "عُد إلى تمريني", action: onDone)
                .padding()
        }
    }

    private var hero: some View {
        VStack(spacing: 16) {
            ZStack {
                CircleProgress(progress: summary.accuracyProgress)
                Image(systemName: "checkmark")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Color(.successGreen))
            }
            .frame(width: ringSize, height: ringSize)
            .accessibilityHidden(true)

            VStack(spacing: 4) {
                Text(headline)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color(.successGreen))
                Text(title)
                    .font(.largeTitle.weight(.heavy))
                Text(detail)
                    .font(.headline)
                Text(footnote)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
        }
    }

    private var results: some View {
        VStack(spacing: 0) {
            ForEach(Array(summary.results.enumerated()), id: \.offset) { index, result in
                if index > 0 {
                    Divider()
                }
                VStack(spacing: 8) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(result.name)
                            .font(.headline)
                        Spacer()
                        Text("\(result.done.arabic) من \(result.target.counted(.rep))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                    ProgressView(value: result.progress)
                        .tint(Color.brand)
                }
                .padding()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(result.name): \(result.done.arabic) من \(result.target.counted(.rep))")
            }
        }
        .background(Color(.cardBackground), in: .rect(cornerRadius: .cardCorner))
    }

    private var feelings: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("كيف شعرت؟")
                    .font(.headline)
                Text("اختياري")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            AdaptiveStack(spacing: 8) {
                ForEach(Feeling.allCases, id: \.self) { feeling in
                    let isSelected = selectedFeeling == feeling
                    Button {
                        onSelectFeeling(feeling)
                    } label: {
                        Text(feeling.title)
                            .font(.headline)
                            .foregroundStyle(isSelected ? Color.black : Color.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(isSelected ? Color.brand : Color(.secondaryFill), in: .capsule)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("التمرين \(feeling.title)")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }
}

#Preview("بدون اختيار") {
    let viewModel = TrainingViewModel.preview(.summary)
    return SummaryView(summary: viewModel.summary, headline: viewModel.summaryHeadline, title: viewModel.summaryTitle,
                       detail: viewModel.summaryDetail, footnote: viewModel.summaryFootnote, selectedFeeling: nil, onSelectFeeling: { _ in }, onDone: {})
        .appEnvironment()
}

#Preview("مناسب") {
    let viewModel = TrainingViewModel.preview(.summary)
    return SummaryView(summary: viewModel.summary, headline: viewModel.summaryHeadline, title: viewModel.summaryTitle,
                       detail: viewModel.summaryDetail, footnote: viewModel.summaryFootnote, selectedFeeling: .right, onSelectFeeling: { _ in }, onDone: {})
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    let viewModel = TrainingViewModel.preview(.summary)
    return SummaryView(summary: viewModel.summary, headline: viewModel.summaryHeadline, title: viewModel.summaryTitle,
                       detail: viewModel.summaryDetail, footnote: viewModel.summaryFootnote, selectedFeeling: .right, onSelectFeeling: { _ in }, onDone: {})
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
