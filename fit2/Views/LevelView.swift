import SwiftUI

/// شاشة اختيار مستوى اللياقة (الخطوة 1 من 5)
struct LevelView: View {
    @State private var viewModel: LevelViewModel

    init(viewModel: LevelViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? LevelViewModel())
    }

    var body: some View {
        ZStack {
            Color.screenBackground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                StepHeader(
                    step: viewModel.currentStep,
                    totalSteps: viewModel.totalSteps,
                    title: "مستواك",
                    onBack: viewModel.backTapped,
                    onAccessibility: viewModel.accessibilityTapped
                )

                Text("وش مستوى لياقتك؟")
                    .font(Typography.largeTitle.weight(.heavy))
                    .foregroundStyle(.white)
                    .padding(.top, 28)

                Text("على حسبه أقرّر كم أشرح لك. تقدر تغيّره بأي وقت.")
                    .font(Typography.callout)
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.top, 12)

                VStack(spacing: 12) {
                    ForEach(FitnessLevel.allCases) { level in
                        OptionCard(
                            title: title(for: level),
                            subtitle: subtitle(for: level),
                            isSelected: viewModel.selectedLevel == level
                        ) {
                            viewModel.select(level)
                        }
                    }
                }
                // VoiceOver يعرف إن البطاقات الثلاث خيارات لسؤال واحد
                .accessibilityElement(children: .contain)
                .accessibilityLabel("مستوى اللياقة")
                .padding(.top, 48)

                Spacer()

                PrimaryButton(title: "التالي", action: viewModel.nextTapped)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 20)
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    // MARK: - Content

    private func title(for level: FitnessLevel) -> LocalizedStringKey {
        switch level {
        case .beginner: "مبتدئ"
        case .intermediate: "متوسط"
        case .advanced: "متمرّس"
        }
    }

    private func subtitle(for level: FitnessLevel) -> LocalizedStringKey {
        switch level {
        case .beginner: "أشرح لك كل حركة خطوة بخطوة"
        case .intermediate: "أشرح الحركة أول مرة بس"
        case .advanced: "أصحح لك بدون شرح"
        }
    }
}

#Preview {
    LevelView()
}
