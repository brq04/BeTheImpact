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
                .spokenLabel(spokenStep(index, step))  // تعديل: الخطوة تنقال مشكّلة، ورقمها ترتيبي
            }
        }
    }

    // تعديل: VoiceOver يقول "الخطوة الأولى، الثانية، الثالثة" بدل "الخطوة واحد، اثنين، ثلاثة".
    // الإنقليزي يبقى زي ما هو: "Step 1".
    private static let ordinals = ["الأولى", "الثانية", "الثالثة", "الرابعة", "الخامسة",
                                   "السادسة", "السابعة", "الثامنة", "التاسعة", "العاشرة"]

    private func spokenStep(_ index: Int, _ step: String) -> String {
        guard Locale.appIsArabic, Self.ordinals.indices.contains(index) else {
            return String(localized: "الخطوة \((index + 1).arabic): \(step).")
        }
        return "الخطوة \(Self.ordinals[index]): \(step)."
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
