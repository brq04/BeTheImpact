import SwiftUI

/// The correct reps: a big number, then what it counts. VoiceOver reads both as one sentence.
struct ScoreText: View {
    let summary: WorkoutSummary
    let size: CGFloat
    var showsTotal = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            BigNumber(summary.correctReps, size: size)
            Text(showsTotal ? summary.scoreCaption : summary.correctReps.word(.correctRep))
                .font(.title3.weight(.heavy))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(showsTotal ? summary.spokenScore : summary.correctReps.counted(.correctRep))
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 32) {
        ScoreText(summary: TrainingViewModel.preview(.summary).summary, size: 128)
        ScoreText(summary: TrainingViewModel.preview(.summary).summary, size: 86, showsTotal: false)
    }
    .padding()
    .appEnvironment()
}

#Preview("خط كبير جدًا") {
    ScoreText(summary: TrainingViewModel.preview(.summary).summary, size: 86)
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
