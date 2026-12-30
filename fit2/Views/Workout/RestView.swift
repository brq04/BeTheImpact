import SwiftUI

/// The break between two sets, with a countdown.
struct RestView: View {
    let secondsLeft: Int
    let unitText: String
    let timerLabel: String       // read by VoiceOver
    let progress: Double         // 1 → 0
    let finishedText: String
    let nextText: String
    let nextButtonTitle: String
    let nextButtonSymbol: String
    let isNewExerciseNext: Bool
    let onNext: () -> Void
    let onExtend: () -> Void
    let onRestart: () -> Void

    @ScaledMetric(relativeTo: .largeTitle) private var scaledSize: CGFloat = 248
    private var ringSize: CGFloat { min(scaledSize, 300) }      // never wider than the screen

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                timer

                Text(finishedText)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                nextCard
            }
            .padding()
            .frame(maxWidth: .infinity)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                AppButton(verbatim: nextButtonTitle, symbol: nextButtonSymbol, action: onNext)
                if isNewExerciseNext {
                    AppButton(title: "أحتاج راحة أطول", symbol: "plus", kind: .secondary, action: onExtend)
                } else {
                    AppButton(title: "أعد المجموعة", symbol: "arrow.counterclockwise", kind: .secondary, action: onRestart)
                }
            }
            .padding()
        }
    }

    private var timer: some View {
        ZStack {
            CircleProgress(progress: progress, lineWidth: 12)

            VStack(spacing: 0) {
                BigNumber(secondsLeft, size: 104)
                Text(unitText)
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            .padding(32)
        }
        .frame(width: ringSize, height: ringSize)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(timerLabel)
        .accessibilityAddTraits(.updatesFrequently)
    }

    private var nextCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "dumbbell.fill")
                .font(.title3)
                .foregroundStyle(Color.brand)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text("بعدها")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text(nextText)
                    .font(.headline)
                    .spokenLabel(nextText)  // تعديل: أسماء التمارين تنقال بالإنقليزي
            }
            Spacer(minLength: 0)
        }
        .padding()
        .background(Color(.cardBackground), in: .rect(cornerRadius: .cardCorner))
        .accessibilityElement(children: .combine)
    }
}

#Preview("راحة") { RestView.preview(.preview(.resting)) }
#Preview("قبل تمرين جديد") { RestView.preview(.lastSetPreview) }
#Preview("خط كبير جدًا") { RestView.preview(.preview(.resting)).dynamicTypeSize(.accessibility3) }

private extension RestView {
    static func preview(_ viewModel: TrainingViewModel) -> some View {
        RestView(secondsLeft: viewModel.rest.secondsLeft, unitText: viewModel.restUnitText,
                 timerLabel: viewModel.restTimerLabel, progress: viewModel.rest.progress,
                 finishedText: viewModel.restFinishedText, nextText: viewModel.nextSetText,
                 nextButtonTitle: viewModel.nextButtonTitle, nextButtonSymbol: viewModel.nextButtonSymbol,
                 isNewExerciseNext: !viewModel.isNextSetSameExercise, onNext: {}, onExtend: {}, onRestart: {})
            .appEnvironment()
    }
}
