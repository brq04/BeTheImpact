import SwiftUI

/// What the user achieved, shown when the workout ends.
struct SummaryView: View {
    let summary: WorkoutSummary
    let headline: String
    let title: String
    let detail: String
    let selectedFeeling: Feeling?
    let onSelectFeeling: (Feeling) -> Void
    let onDone: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .largeTitle) private var ringSize: CGFloat = 132

    /// Side by side normally. Stacked when the user picks an accessibility text size.
    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 8))
            : AnyLayout(HStackLayout(spacing: 8))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                hero
                stats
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
                ProgressRing(progress: summary.accuracyProgress)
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
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
        }
    }

    private var stats: some View {
        layout {
            stat(value: "\(summary.minutes.arabic) د", label: "المدة", spoken: "المدة \(summary.minutes.arabic) دقيقة")
            if let calories = summary.calories {
                stat(value: calories.arabic, label: "سعرة", spoken: "\(calories.arabic) سعرة")
            }
            stat(value: summary.corrections.arabic, label: "تصحيحات", spoken: "التصحيحات \(summary.corrections.arabic)")
        }
    }

    private func stat(value: String, label: String, spoken: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.title2.weight(.bold))
                .monospacedDigit()
            Text(label)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial, in: .rect(cornerRadius: 20))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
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
                        Text("\(result.done.arabic) من \(result.target.arabic) \(result.unit)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                    ProgressView(value: result.progress)
                        .tint(Color.brand)
                }
                .padding()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(result.name): \(result.done.arabic) من \(result.target.arabic) \(result.unit)")
            }
        }
        .background(Color(.cardBackground), in: .rect(cornerRadius: 22))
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

            layout {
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
    let viewModel = WorkoutViewModel.preview(.summary)
    return SummaryView(summary: viewModel.summary, headline: viewModel.summaryHeadline, title: viewModel.summaryTitle,
                       detail: viewModel.summaryDetail, selectedFeeling: nil, onSelectFeeling: { _ in }, onDone: {})
        .appEnvironment()
}

#Preview("مناسب") {
    let viewModel = WorkoutViewModel.preview(.summary)
    return SummaryView(summary: viewModel.summary, headline: viewModel.summaryHeadline, title: viewModel.summaryTitle,
                       detail: viewModel.summaryDetail, selectedFeeling: .right, onSelectFeeling: { _ in }, onDone: {})
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    let viewModel = WorkoutViewModel.preview(.summary)
    return SummaryView(summary: viewModel.summary, headline: viewModel.summaryHeadline, title: viewModel.summaryTitle,
                       detail: viewModel.summaryDetail, selectedFeeling: .right, onSelectFeeling: { _ in }, onDone: {})
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
