import SwiftUI

/// شاشة إعدادات الوصول
struct AccessibilityView: View {
    @State private var viewModel: AccessibilityViewModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(viewModel: AccessibilityViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? AccessibilityViewModel())
    }

    var body: some View {
        ZStack {
            Color.screenBackground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                RoundButton(symbol: "chevron.backward", label: "رجوع", action: viewModel.backTapped)

                Text("إعدادات الوصول")
                    .font(Typography.largeTitle.weight(.heavy))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 28)

                Text("أخذناها من إعدادات جوالك. عدّل ما تشاء.")
                    .font(Typography.body)
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        settingsCard
                    }
                    .padding(.top, 32)
                }
                .scrollIndicators(.hidden)

                AppButton(title: "تم", action: viewModel.doneTapped)
            }
            .padding(.horizontal)
            .padding(.vertical, 20)
        }
        // نحفظ الإعدادات عند أي تغيير
        .onChange(of: viewModel.settings) { viewModel.saveSettings() }
    }

    // MARK: - Parts

    private var settingsCard: some View {
        SettingsCard {
            SettingRow(
                symbol: "speaker.wave.2.fill",
                title: "التصحيح بالصوت",
                subtitle: "صوت التطبيق فقط وقت التمرين. VoiceOver يصمت حتى تلمس الشاشة"
            ) {
                // عنوان التبديل فاضي لأن عنوان الصف يُقرأ معه، فما يتكرر
                Toggle("", isOn: $viewModel.settings.voiceGuidance)
                    .labelsHidden()
            }

            SettingRow(
                symbol: "applewatch.radiowaves.left.and.right",
                title: "اهتزاز مع كل عدّة",
                subtitle: "اهتزازات الساعة نفسها التي تعرفها"
            ) {
                Toggle("", isOn: $viewModel.settings.hapticPerRep)
                    .labelsHidden()
            }

            SettingRow(
                symbol: "textformat",
                title: "حجم النص",
                subtitle: "يتبع حجم الخط في جوالك"
            ) {
                Text(textSizeName)
                    .font(Typography.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Content

    /// اسم حجم الخط الحالي في إعدادات الجوال
    private var textSizeName: LocalizedStringKey {
        switch dynamicTypeSize {
        case .xSmall, .small: "صغير"
        case .medium, .large: "عادي"
        case .xLarge, .xxLarge, .xxxLarge: "كبير"
        default: "كبير جدًا"
        }
    }
}

#Preview {
    AccessibilityView()
        .appEnvironment()
}
