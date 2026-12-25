import SwiftUI

/// A short numbered list inside a card. VoiceOver reads each step in one stop.
struct NumberedSteps: View {
    let steps: [String]

    @ScaledMetric(relativeTo: .headline) private var circleSize: CGFloat = 30

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                if index > 0 {
                    Divider()
                }
                HStack(spacing: 14) {
                    Text((index + 1).arabic)
                        .font(.headline)
                        .foregroundStyle(Color.brand)
                        .frame(width: circleSize, height: circleSize)
                        .background(Color.brand.opacity(0.18), in: .circle)
                    Text(step)
                        .font(.body)
                    Spacer(minLength: 0)
                }
                .padding()
                .accessibilityElement(children: .combine)
            }
        }
        .background(Color(.cardBackground), in: .rect(cornerRadius: .cardCorner))
    }
}

#Preview {
    NumberedSteps(steps: TrainingExercise.squat.steps)
        .padding()
        .appEnvironment()
}
