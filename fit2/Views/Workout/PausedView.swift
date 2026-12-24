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

                InfoChip(text: "تابع بنقرتين بإصبعين، أو بنقرتين على الساعة", symbol: "applewatch")
            }
            .padding(.horizontal, 32)
            .frame(maxWidth: .infinity)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                AppButton(title: "تابع", symbol: "play.fill", action: onResume)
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
            Circle()
                .stroke(Color.white.opacity(0.12), lineWidth: 9)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.white.opacity(0.6), style: StrokeStyle(lineWidth: 9, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Image(systemName: "pause.fill")
                .font(.largeTitle)
        }
        .frame(width: 148, height: 148)
        .accessibilityHidden(true)
    }
}

#Preview {
    let viewModel = WorkoutViewModel.preview(.paused)
    return PausedView(detail: viewModel.pausedDetail, progress: viewModel.setProgress,
                      onResume: {}, onRestart: {}, onEnd: {})
        .appEnvironment()
}
