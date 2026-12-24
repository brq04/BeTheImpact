import SwiftUI

/// The break between two sets, with a countdown.
struct RestView: View {
    let timeText: String
    let timerLabel: String       // read by VoiceOver
    let progress: Double         // 1 → 0
    let finishedText: String
    let nextText: String
    let nextButtonTitle: String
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
                AppButton(title: nextButtonTitle, symbol: isNewExerciseNext ? "arrow.forward" : "play.fill", action: onNext)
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

            VStack(spacing: 2) {
                Text(timeText)
                    .font(.largeTitle.weight(.bold))
                    .monospacedDigit()
                Text("خذ نفسًا")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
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
            }
            Spacer(minLength: 0)
        }
        .padding()
        .background(.ultraThinMaterial, in: .rect(cornerRadius: 24))
        .accessibilityElement(children: .combine)
    }
}

#Preview("راحة") {
    let viewModel = TrainingViewModel.preview(.resting)
    return RestView(timeText: viewModel.restTimeText, timerLabel: viewModel.restTimerLabel,
                    progress: viewModel.rest.progress, finishedText: viewModel.restFinishedText,
                    nextText: viewModel.nextSetText, nextButtonTitle: viewModel.nextButtonTitle,
                    isNewExerciseNext: false, onNext: {}, onExtend: {}, onRestart: {})
        .appEnvironment()
}

#Preview("قبل تمرين جديد") {
    let viewModel = TrainingViewModel.lastSetPreview
    return RestView(timeText: viewModel.restTimeText, timerLabel: viewModel.restTimerLabel,
                    progress: viewModel.rest.progress, finishedText: viewModel.restFinishedText,
                    nextText: viewModel.nextSetText, nextButtonTitle: viewModel.nextButtonTitle,
                    isNewExerciseNext: true, onNext: {}, onExtend: {}, onRestart: {})
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    let viewModel = TrainingViewModel.preview(.resting)
    return RestView(timeText: viewModel.restTimeText, timerLabel: viewModel.restTimerLabel,
                    progress: viewModel.rest.progress, finishedText: viewModel.restFinishedText,
                    nextText: viewModel.nextSetText, nextButtonTitle: viewModel.nextButtonTitle,
                    isNewExerciseNext: false, onNext: {}, onExtend: {}, onRestart: {})
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
