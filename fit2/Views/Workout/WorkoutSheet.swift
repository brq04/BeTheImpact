import SwiftUI

/// The glass sheet at the bottom of the workout. The number comes first, everything else is smaller.
struct WorkoutSheet: View {
    let feedback: WorkoutFeedback
    let repsDone: Int
    let repsTarget: Int
    let repsLabel: String
    let onCountManually: () -> Void
    let onRestart: () -> Void
    let onPause: () -> Void
    let onSkip: () -> Void

    private var isSuccess: Bool { feedback.tone == .success }

    var body: some View {
        VStack(spacing: 16) {
            AdaptiveStack(spacing: 16) {
                BigNumber(repsDone, size: 120, color: isSuccess ? Color(.successGreen) : .white)
                    .accessibilityLabel(repsLabel)
                texts
                Spacer(minLength: 0)
            }

            SegmentedBar(total: repsTarget, done: repsDone, color: isSuccess ? Color(.successGreen) : .brand, height: 10)

            if feedback.canCountManually {
                AppButton(title: "احتسب العدّة", kind: .secondary, action: onCountManually)
            }

            controls
        }
        .padding(20)
        .background(.ultraThinMaterial, in: .rect(cornerRadius: .sheetCorner))
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("من \(repsTarget.arabic)")
                .font(.title.weight(.bold))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)      // the number already says it
            Text(feedback.hint)
                .font(.headline)
                .spokenLabel(feedback.hint)     // تعديل: التذكير ينقال مشكّل
        }
    }

    private var controls: some View {
        HStack(alignment: .bottom, spacing: 20) {
            ControlButton(title: "أعد المجموعة", caption: "أعد",
                          symbol: "arrow.counterclockwise", action: onRestart)
            ControlButton(title: "أوقف مؤقتًا", caption: "أوقف", symbol: "pause.fill",
                          hint: "أو انقر نقرتين بإصبعين في أي مكان", isPrimary: true, action: onPause)
            ControlButton(title: "تخطَّ التمرين", caption: "تخطَّ",
                          symbol: "forward.end.fill", action: onSkip)
        }
    }
}

#Preview("يعدّ") { WorkoutSheet.preview(.counting) }
#Preview("احتُسبت") { WorkoutSheet.preview(.counted) }
#Preview("لم أرها") { WorkoutSheet.preview(.unsure) }
#Preview("خط كبير جدًا") {
    ScrollView { WorkoutSheet.preview(.counting) }.dynamicTypeSize(.accessibility3)
}

private extension WorkoutSheet {
    static func preview(_ state: WorkoutState) -> some View {
        let viewModel = TrainingViewModel.preview(state)
        return WorkoutSheet(feedback: viewModel.feedback, repsDone: viewModel.repsDone, repsTarget: viewModel.repsTarget,
                            repsLabel: viewModel.repsLabel, onCountManually: {}, onRestart: {}, onPause: {}, onSkip: {})
            .padding(8)
            .appEnvironment()
    }
}
