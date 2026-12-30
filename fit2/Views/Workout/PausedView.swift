import SwiftUI

/// Shown while the workout is paused. The ring says where the user stopped.
struct PausedView: View {
    let detail: String
    let repsDone: Int
    let repsTarget: Int
    let repsLabel: String
    let onResume: () -> Void
    let onRestart: () -> Void
    let onEnd: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                RepRing(done: repsDone, total: repsTarget, label: repsLabel)
                    .padding(.top, 32)
                    .accessibilitySortPriority(-1)      // after "paused"

                VStack(spacing: 6) {
                    Text("متوقف")
                        .font(.largeTitle.weight(.bold))
                    Text(detail)
                        .font(.body)
                        .spokenLabel(detail)  // تعديل: أسماء التمارين تنقال بالإنقليزي
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
            }
            .accessibilityElement(children: .contain)
            .padding(.horizontal, 32)
            .frame(maxWidth: .infinity)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                AppButton(title: "تابع التمرين", symbol: "play.fill", action: onResume)
                    .accessibilityHint("أو انقر نقرتين بإصبعين في أي مكان")
                AppButton(title: "أعد المجموعة", symbol: "arrow.counterclockwise", kind: .secondary, action: onRestart)
                Button("أنهِ التمرين", role: .destructive, action: onEnd)
                    .font(.headline)
                    .foregroundStyle(.red)
                    .padding(.vertical, 12)
            }
            .padding()
        }
    }
}

#Preview {
    let viewModel = TrainingViewModel.preview(.paused)
    return PausedView(detail: viewModel.positionText, repsDone: viewModel.repsDone, repsTarget: viewModel.repsTarget,
                      repsLabel: viewModel.repsLabel, onResume: {}, onRestart: {}, onEnd: {})
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    let viewModel = TrainingViewModel.preview(.paused)
    return PausedView(detail: viewModel.positionText, repsDone: viewModel.repsDone, repsTarget: viewModel.repsTarget,
                      repsLabel: viewModel.repsLabel, onResume: {}, onRestart: {}, onEnd: {})
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
