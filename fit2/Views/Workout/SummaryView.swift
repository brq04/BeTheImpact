import SwiftUI

/// What the user achieved: the correct reps first, then each exercise, then one thing to work on.
/// Also shown when the user ends the workout early, to say what is saved and how to continue.
struct SummaryView: View {
    let summary: WorkoutSummary
    let headline: String
    var isEndedEarly = false
    let onDone: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                hero
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(isEndedEarly ? summary.results : summary.orderedResults) { result in
                        ResultRow(result: result, isEndedEarly: isEndedEarly)
                        Divider()
                    }
                    notes
                        .padding(.top, 16)
                }
                .padding(.horizontal)
            }
        }
        .safeAreaInset(edge: .bottom) {
            AppButton(title: "تم", action: onDone)
                .padding()
        }
    }

    // MARK: - Hero

    private var hero: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(headline)
                .font(.headline.weight(.bold))
                .foregroundStyle(Color(.softCream))
            ScoreText(summary: summary, size: 128, showsTotal: !isEndedEarly)
        }
        .padding(.horizontal, 22)
        .padding(.top, 8)
        .padding(.bottom, 32)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .bottomTrailing) {
            if !isLarge {
                Kettlebell(height: 262)
                    .padding(.trailing, -84)
                    .padding(.bottom, -10)
            }
        }
        .background(alignment: .bottom) {
            // Taller than the text, so it also fills the space behind the status bar.
            LinearGradient(colors: [.warmTop, .warmBottom], startPoint: .top, endPoint: .bottom)
                .padding(.top, -400)
        }
        .clipShape(HeroClip())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    // MARK: - Notes

    @ViewBuilder
    private var notes: some View {
        VStack(alignment: .leading, spacing: 12) {
            if isEndedEarly {
                note("التالي", String(localized: "أكمل الباقي من «تمريني»."))
            } else {
                if let best = summary.bestText {
                    note("أفضل تمرين", best)
                }
                if let focus = summary.focusText {
                    note("ركّز المرة القادمة على", focus)
                }
            }
        }
    }

    private func note(_ title: LocalizedStringKey, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.callout.weight(.semibold))
                .foregroundStyle(Color(.softCream))
            Text(text)
                .font(.title3.weight(.bold))
                .spokenLabel(text)  // تعديل: أسماء التمارين تنقال بالإنقليزي
        }
        .accessibilityElement(children: .combine)
    }
}

/// Cuts the kettlebell at the bottom and the sides, but leaves the colour above the text.
private struct HeroClip: Shape {
    func path(in rect: CGRect) -> Path {
        Path(CGRect(x: rect.minX, y: rect.minY - 400, width: rect.width, height: rect.height + 400))
    }
}

/// One exercise: its correct reps, or how far the user got before leaving.
private struct ResultRow: View {
    let result: ExerciseResult
    let isEndedEarly: Bool

    private var isTrained: Bool { result.counted > 0 }

    var body: some View {
        AdaptiveStack {
            Text(result.name)
                .font(.title3.weight(.bold))
                .foregroundStyle(isTrained ? .primary : .secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            if isTrained && !isEndedEarly {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(result.correct.arabic)
                        .font(.largeTitle.weight(.heavy))
                        .monospacedDigit()
                    Text("من \(result.target.arabic)")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            } else {
                Text(result.statusText)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(isTrained ? .primary : .secondary)
            }
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .ignore)
        .spokenLabel(String(localized: "\(result.name): \(isTrained && !isEndedEarly ? result.spokenScore : result.statusText)"))  // تعديل: أسماء التمارين تنقال بالإنقليزي
    }
}

#Preview("أنهى التمرين") { SummaryView.preview(.preview(.summary)) }
#Preview("خرج مبكرًا") {
    let viewModel = TrainingViewModel.preview(.paused)
    viewModel.endEarly()
    return SummaryView.preview(viewModel)
}
#Preview("خط كبير جدًا") {
    SummaryView.preview(.preview(.summary)).dynamicTypeSize(.accessibility3)
}

private extension SummaryView {
    static func preview(_ viewModel: TrainingViewModel) -> some View {
        SummaryView(summary: viewModel.summary, headline: viewModel.summaryHeadline,
                    isEndedEarly: viewModel.isEndedEarly, onDone: {})
            .appEnvironment()
    }
}
