import SwiftUI

/// شاشة درس الاهتزاز (الخطوة 2 من 5)
struct VibrationLessonView: View {
    @State private var viewModel: VibrationLessonViewModel

    init(viewModel: VibrationLessonViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? VibrationLessonViewModel())
    }

    var body: some View {
        ZStack {
            Color.screenBackground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                StepHeader(
                    step: viewModel.currentStep,
                    totalSteps: viewModel.totalSteps,
                    onBack: viewModel.backTapped,
                    onAccessibility: viewModel.accessibilityTapped
                )

                Text("ثلاثة اهتزازات فقط")
                    .font(Typography.title.weight(.bold))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 28)

                Text("اهتزازات مطابقة لـ Apple Watch. ودون ساعة، يهتزّ الجوال بالطريقة نفسها.")
                    .font(Typography.callout)
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.top, 12)

                // بطاقة وحدة تجمع الصفوف الثلاثة بخطوط فاصلة
                VStack(spacing: 0) {
                    ForEach(Array(viewModel.patterns.enumerated()), id: \.element) { index, pattern in
                        if index > 0 {
                            Rectangle()
                                .fill(.white.opacity(0.08))
                                .frame(height: 1)
                        }

                        LessonRow(
                            number: index + 1,
                            title: title(for: pattern),
                            subtitle: subtitle(for: pattern),
                            beats: pattern.beats,
                            tryLabel: tryLabel(for: pattern)
                        ) {
                            viewModel.tryPattern(pattern)
                        }
                    }
                }
                .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 28))
                .padding(.top, 40)

                Spacer()

                PrimaryButton(title: "فهمت", action: viewModel.continueTapped)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 20)
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    // MARK: - Content

    private func title(for pattern: HapticPattern) -> LocalizedStringKey {
        switch pattern {
        case .correctRep: "عدّة صحيحة"
        case .wrongRep: "عدّة خاطئة، أعدها"
        case .setComplete: "انتهت المجموعة"
        }
    }

    /// ما يسمعه مستخدم VoiceOver على زر "جرّب" لكل نمط
    private func tryLabel(for pattern: HapticPattern) -> LocalizedStringKey {
        switch pattern {
        case .correctRep: "جرّب اهتزاز عدّة صحيحة"
        case .wrongRep: "جرّب اهتزاز عدّة خاطئة"
        case .setComplete: "جرّب اهتزاز انتهاء المجموعة"
        }
    }

    private func subtitle(for pattern: HapticPattern) -> LocalizedStringKey {
        switch pattern {
        case .correctRep: "نقرة واحدة خفيفة"
        case .wrongRep: "نقرتان متتاليتان"
        case .setComplete: "اهتزاز طويل"
        }
    }
}

#Preview {
    VibrationLessonView()
}
