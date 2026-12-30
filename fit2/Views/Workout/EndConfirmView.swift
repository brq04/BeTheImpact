import SwiftUI

/// The sheet that asks before leaving a workout.
struct EndConfirmView: View {
    let message: String
    let skipTitle: String
    let onContinue: () -> Void
    let onSkip: () -> Void
    let onEnd: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("هل تريد إنهاء التمرين؟")
                        .font(.title2.weight(.bold))
                        .accessibilityAddTraits(.isHeader)
                    Text(message)
                        .font(.body)
                        .spokenLabel(message)  // تعديل: أسماء التمارين تنقال بالإنقليزي
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 8) {
                    AppButton(title: "تابع التمرين", symbol: "play.fill", action: onContinue)
                    AppButton(verbatim: skipTitle, symbol: "forward.end.fill", kind: .secondary, action: onSkip)
                    Button("أنهِ التمرين", role: .destructive, action: onEnd)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
            }
            .padding(20)
            .padding(.top, 12)
        }
    }
}

#Preview {
    let viewModel = TrainingViewModel.preview(.counting)
    return EndConfirmView(message: viewModel.endConfirmMessage, skipTitle: viewModel.skipOnlyTitle,
                          onContinue: {}, onSkip: {}, onEnd: {})
        .appEnvironment()
}
