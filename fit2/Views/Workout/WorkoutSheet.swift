import SwiftUI

/// The glass sheet at the bottom of the workout: counter, texts and controls.
struct WorkoutSheet: View {
    let feedback: WorkoutFeedback
    let repsDone: Int
    let repsTarget: Int
    let repsLabel: String
    let onCountManually: () -> Void
    let onRestart: () -> Void
    let onPause: () -> Void
    let onSkip: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            AdaptiveStack(rowAlignment: .top, spacing: 16) {
                texts
                    .frame(maxWidth: .infinity, alignment: .leading)
                RepRing(done: repsDone, total: repsTarget, label: repsLabel,
                        color: feedback.tone == .success ? Color(.successGreen) : .brand)
            }

            controls

            Text("نقرتان بإصبعين في أي مكان توقفان التمرين")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(20)
        .background(.ultraThinMaterial, in: .rect(cornerRadius: 36))
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(feedback.title)
                    .font(.title2.weight(.bold))
                Text(feedback.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let message = feedback.message {
                    Text(message)
                        .font(.subheadline)
                        .padding(.top, 8)
                }
            }
            .accessibilityElement(children: .combine)

            if feedback.canCountManually {
                AppButton(title: "احتسب العدّة", kind: .secondary, action: onCountManually)
            }
        }
    }

    private var controls: some View {
        HStack(alignment: .bottom, spacing: 20) {
            ControlButton(title: "أعد المجموعة", caption: "أعد",
                          symbol: "arrow.counterclockwise", action: onRestart)
            ControlButton(title: "أوقف مؤقتًا", caption: "أوقف",
                          symbol: "pause.fill", isPrimary: true, action: onPause)
            ControlButton(title: "تخطَّ التمرين", caption: "تخطَّ",
                          symbol: "forward.end.fill", action: onSkip)
        }
    }
}

#Preview("يعدّ") {
    let viewModel = TrainingViewModel.preview(.counting)
    return WorkoutSheet(feedback: viewModel.feedback, repsDone: viewModel.repsDone, repsTarget: viewModel.repsTarget,
                        repsLabel: viewModel.repsLabel, onCountManually: {}, onRestart: {}, onPause: {}, onSkip: {})
        .padding(8)
        .appEnvironment()
}

#Preview("لم أرها") {
    let viewModel = TrainingViewModel.preview(.unsure)
    return WorkoutSheet(feedback: viewModel.feedback, repsDone: viewModel.repsDone, repsTarget: viewModel.repsTarget,
                        repsLabel: viewModel.repsLabel, onCountManually: {}, onRestart: {}, onPause: {}, onSkip: {})
        .padding(8)
        .appEnvironment()
}
