import SwiftUI

/// The break between two sets, with a countdown.
struct RestView: View {
    let timeText: String
    let timerLabel: String       // read by VoiceOver
    let progress: Double         // 1 → 0
    let finishedText: String
    let nextText: String
    let nextButtonTitle: String
    let onNext: () -> Void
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
                AppButton(title: nextButtonTitle, symbol: "play.fill", action: onNext)
                AppButton(title: "أعد المجموعة", symbol: "arrow.counterclockwise", kind: .secondary, action: onRestart)
            }
            .padding()
        }
    }

    private var timer: some View {
        ZStack {
            ProgressRing(progress: progress, lineWidth: 12)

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
    let viewModel = WorkoutViewModel.preview(.resting)
    return RestView(timeText: viewModel.restTimeText, timerLabel: viewModel.restTimerLabel,
                    progress: viewModel.restProgress, finishedText: viewModel.restFinishedText,
                    nextText: viewModel.nextSetText, nextButtonTitle: viewModel.nextButtonTitle,
                    onNext: {}, onRestart: {})
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    let viewModel = WorkoutViewModel.preview(.resting)
    return RestView(timeText: viewModel.restTimeText, timerLabel: viewModel.restTimerLabel,
                    progress: viewModel.restProgress, finishedText: viewModel.restFinishedText,
                    nextText: viewModel.nextSetText, nextButtonTitle: viewModel.nextButtonTitle,
                    onNext: {}, onRestart: {})
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
