import SwiftUI

/// The break between two sets, with a countdown.
struct RestView: View {
    let timeText: String
    let timerLabel: String       // read by VoiceOver
    let progress: Double         // 1 → 0
    let finishedText: String
    let nextText: String
    let onNext: () -> Void
    let onRestart: () -> Void

    @ScaledMetric(relativeTo: .largeTitle) private var ringSize: CGFloat = 248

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
                AppButton(title: "ابدأ المجموعة التالية", action: onNext)
                AppButton(title: "أعد المجموعة", symbol: "arrow.counterclockwise", kind: .secondary, action: onRestart)
            }
            .padding()
        }
    }

    private var timer: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.12), lineWidth: 12)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.brand, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))

            VStack(spacing: 2) {
                Text(timeText)
                    .font(.largeTitle.weight(.bold))
                    .monospacedDigit()
                Text("خذ نفسًا")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(6)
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

#Preview {
    let viewModel = WorkoutViewModel.preview(.resting)
    return RestView(timeText: viewModel.restTimeText, timerLabel: viewModel.restTimerLabel,
                    progress: viewModel.restProgress, finishedText: viewModel.restFinishedText,
                    nextText: viewModel.nextSetText, onNext: {}, onRestart: {})
        .appEnvironment()
}
