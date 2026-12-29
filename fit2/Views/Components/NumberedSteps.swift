import SwiftUI

/// A short numbered list. Every step is white, and ends with a full stop so VoiceOver pauses after it.
struct NumberedSteps: View {
    let steps: [String]

    @ScaledMetric(relativeTo: .title) private var numberWidth: CGFloat = 26

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                if index > 0 {
                    Divider()
                }
                HStack(alignment: .firstTextBaseline, spacing: 16) {
                    Text((index + 1).arabic)
                        .font(.title.weight(.heavy))
                        .frame(minWidth: numberWidth)
                    Text(verbatim: step + ".")
                        .font(.title3.weight(.semibold))
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 12)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("الخطوة \((index + 1).arabic): \(step).")
            }
        }
    }
}

#Preview {
    NumberedSteps(steps: TrainingExercise.squat.steps)
        .padding()
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    ScrollView { NumberedSteps(steps: TrainingExercise.squat.steps) }
        .padding()
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
