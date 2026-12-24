import SwiftUI

/// Shown while the workout is paused.
struct PausedView: View {
    let detail: String
    let progress: Double     // 0–1, reps done in this set
    let onResume: () -> Void
    let onRestart: () -> Void
    let onEnd: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ring
                    .padding(.top, 48)

                VStack(spacing: 6) {
                    Text("متوقف")
                        .font(.largeTitle.weight(.bold))
                    Text(detail)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)

                InfoChip(text: "انقر نقرتين بإصبعين لتتابع", symbol: "hand.tap.fill")
            }
            .padding(.horizontal, 32)
            .frame(maxWidth: .infinity)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                AppButton(title: "تابع التمرين", symbol: "play.fill", action: onResume)
                AppButton(title: "أعد المجموعة", symbol: "arrow.counterclockwise", kind: .secondary, action: onRestart)
                Button("إنهاء التمرين", action: onEnd)
                    .font(.headline)
                    .padding(.vertical, 12)
            }
            .padding()
        }
    }

    /// How far the set got, with a pause mark inside. Decoration only: the text says the same.
    private var ring: some View {
        ZStack {
            CircleProgress(progress: progress, lineWidth: 9, color: .white.opacity(0.6))
            Image(systemName: "pause.fill")
                .font(.largeTitle)
        }
        .frame(width: 148, height: 148)
        .accessibilityHidden(true)
    }
}

#Preview {
    let viewModel = TrainingViewModel.preview(.paused)
    return PausedView(detail: viewModel.pausedDetail, progress: viewModel.setProgress,
                      onResume: {}, onRestart: {}, onEnd: {})
        .appEnvironment()
}
