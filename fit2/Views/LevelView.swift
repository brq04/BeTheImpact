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
                    title: String(localized: "مستواك"),
                    onBack: viewModel.backTapped,
                    onAccessibility: viewModel.accessibilityTapped
                )

                Text("وش مستوى لياقتك؟")
                    .font(Typography.largeTitle.weight(.heavy))
                    .foregroundStyle(.white)
                    .padding(.top, 28)

                Text("على حسبه أقرّر أبدأ لك بالشرح أو بالكاميرا مباشرة.")
                    .font(Typography.body)
                    .foregroundStyle(.secondary)
                    .padding(.top, 12)

                VStack(spacing: 12) {
                    ForEach(FitnessLevel.allCases) { level in
                        OptionCard(
                            title: level.title,
                            subtitle: level.subtitle,
                            isSelected: viewModel.selectedLevel == level
                        ) {
                            viewModel.select(level)
                        }
                    }
                }
                // VoiceOver يعرف إن البطاقتين خيارات لسؤال واحد
                .accessibilityElement(children: .contain)
                .accessibilityLabel("مستوى اللياقة")
                .padding(.top, 48)

                Spacer()

                AppButton(title: "التالي", action: viewModel.nextTapped)
            }
            .padding(.horizontal)
            .padding(.vertical, 20)
        }
    }
}

#Preview {
    LevelView()
        .appEnvironment()
}
