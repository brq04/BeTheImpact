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
                    .font(Typography.largeTitle.weight(.heavy))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 28)

                Text(instruction)
                    .font(Typography.body)
                    .foregroundStyle(.secondary)
                    .padding(.top, 12)

                // بطاقة وحدة تجمع الصفوف الثلاثة بخطوط فاصلة
                VStack(spacing: 0) {
                    ForEach(Array(viewModel.patterns.enumerated()), id: \.element) { index, pattern in
                        if index > 0 {
                            Divider()
                        }

                        LessonRow(
                            number: index + 1,
                            title: title(for: pattern),
                            subtitle: subtitle(for: pattern),
                            beats: pattern.beats,
                            tryLabel: tryLabel(for: pattern)
                        ) {
                            tryPattern(pattern)
                        }
                    }
                }
                .background(Color(.cardBackground), in: .rect(cornerRadius: .cardCorner))
                .padding(.top, 40)

                Spacer()

                AppButton(title: "فهمت", action: viewModel.continueTapped)
            }
            .padding(.horizontal)
            .padding(.vertical, 20)
        }
        .onAppear(perform: viewModel.appeared)
        .onDisappear(perform: viewModel.disappeared)
    }

    /// The text above the buttons changes when the watch app is closed, so VoiceOver has to say it.
    private func tryPattern(_ pattern: HapticPattern) {
        viewModel.tryPattern(pattern)
        guard viewModel.needsWatchApp else { return }
        AccessibilityNotification.Announcement(String(localized: "افتح «مدربي» على ساعتك، ثم اضغط «جرّب».")).post()
    }

    // MARK: - Content

    private var instruction: LocalizedStringKey {
        viewModel.needsWatchApp ? "افتح «مدربي» على ساعتك، ثم اضغط «جرّب»." : "اضغط «جرّب»، وتهتز ساعتك."
    }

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
        .appEnvironment()
}
