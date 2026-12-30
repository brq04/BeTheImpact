import SwiftUI

/// The user's card, then their name, their plan and the accessibility settings.
struct ProfileView: View {
    @State private var viewModel: ProfileViewModel
    @State private var cardPicture: Image?      // the card, ready to share

    init(store: DataStore) {
        _viewModel = State(initialValue: ProfileViewModel(store: store))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    card
                    lines
                }
                .padding()
            }
            .navigationTitle("حسابي")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if let cardPicture {
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: cardPicture,
                                  preview: SharePreview("بطاقتي في «مدربي»", image: cardPicture)) {
                            Label("شارك بطاقتك", systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
            .onChange(of: viewModel.totals, initial: true, drawCard)
            .onChange(of: viewModel.name, drawCard)
            .alert("اسمك", isPresented: $viewModel.isNamePresented) {
                TextField("اسمك", text: $viewModel.newName)
                    .textContentType(.givenName)
                Button("إلغاء", role: .cancel) {}
                Button("حفظ", action: viewModel.saveName)
            } message: {
                Text("يظهر في بطاقتك.")
            }
            // تعديل: اختيار اللغة، وبعده تنبيه إن اللغة تتغير لما ينفتح التطبيق مرة ثانية.
            .confirmationDialog("لغة التطبيق", isPresented: $viewModel.isLanguagePresented, titleVisibility: .visible) {
                ForEach(viewModel.languages, id: \.code) { language in
                    Button(language.name) { viewModel.chooseLanguage(language.code) }
                }
                Button("إلغاء", role: .cancel) {}
            }
            .alert("لغة التطبيق", isPresented: $viewModel.isLanguageNoticePresented) {
                Button("حسنًا", role: .cancel) {}
            } message: {
                Text(verbatim: viewModel.languageNotice)
            }
        }
    }

    private var card: ProfileCard { ProfileCard(name: viewModel.name, totals: viewModel.totals) }

    private var lines: some View {
        VStack(spacing: 0) {
            Button(action: viewModel.editName) {
                SettingLine(title: "الاسم", value: viewModel.nameText, symbol: "pencil")
            }
            .accessibilityLabel("الاسم: \(viewModel.nameText)")
            .accessibilityHint("غيّر اسمك")
            Divider()
            NavigationLink { PlanEditor(viewModel: viewModel) } label: {
                SettingLine(title: "الخطة", value: viewModel.planText)
            }
            .accessibilityLabel("الخطة: \(viewModel.planText)")
            .accessibilityHint("غيّر خطتك")
            Divider()
            NavigationLink { LevelEditor(viewModel: viewModel) } label: {
                SettingLine(title: "المستوى", value: viewModel.level.titleText)
            }
            .accessibilityLabel("المستوى: \(viewModel.level.titleText)")
            .accessibilityHint("غيّر مستواك")
            Divider()
            NavigationLink { AccessibilityEditor() } label: {
                SettingLine(title: "إعدادات الوصول")
            }
            Divider()
            // تعديل: سطر اللغة، يفتح اختيار العربية أو English.
            Button(action: viewModel.editLanguage) {
                SettingLine(title: "اللغة", value: viewModel.languageText, symbol: "globe")
            }
            .accessibilityLabel("اللغة: \(viewModel.languageText)")
            .accessibilityHint("غيّر لغة التطبيق")
        }
        .buttonStyle(.plain)
    }

    /// Draws the card as a picture, always at the normal text size.
    private func drawCard() {
        guard viewModel.hasCardToShare else {
            cardPicture = nil
            return
        }
        let picture = card
            .frame(width: 290)
            .padding(24)
            .background(.black)
            .appEnvironment()
            .environment(\.layoutDirection, Locale.appIsArabic ? .rightToLeft : .leftToRight)
            .dynamicTypeSize(.large)
        let renderer = ImageRenderer(content: picture)
        renderer.scale = 3
        cardPicture = renderer.uiImage.map(Image.init(uiImage:))
    }
}

/// One line of the profile: what it is, and its value now.
private struct SettingLine: View {
    let title: LocalizedStringKey
    var value: String?
    var symbol = "chevron.forward"

    var body: some View {
        AdaptiveStack {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 8) {
                if let value {
                    Text(value)
                        .lineLimit(1)
                }
                Image(systemName: symbol)
                    .font(.footnote.weight(.semibold))
            }
            .font(.body)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 16)
        .contentShape(.rect)
    }
}

/// The plan screen opened from the profile. Saving goes back.
private struct PlanEditor: View {
    let viewModel: ProfileViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        PlanPickerView(store: viewModel.store) { plan in
            viewModel.choosePlan(plan)
            dismiss()
        }
    }
}

/// The level screen opened from the profile. A choice is saved right away.
private struct LevelEditor: View {
    let viewModel: ProfileViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("على حسبه أقرّر أبدأ لك بالشرح أو بالكاميرا مباشرة.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                VStack(spacing: 12) {
                    ForEach(FitnessLevel.allCases) { level in
                        OptionCard(title: level.title, subtitle: level.subtitle,
                                   isSelected: viewModel.level == level) {
                            viewModel.chooseLevel(level)
                        }
                    }
                }
                .accessibilityElement(children: .contain)
                .accessibilityLabel("مستوى اللياقة")
            }
            .padding()
        }
        .navigationTitle("المستوى")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// The same accessibility screen as in the first launch. It has its own back button.
private struct AccessibilityEditor: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        AccessibilityView(viewModel: AccessibilityViewModel(onDone: { dismiss() }, onBack: { dismiss() }))
            .toolbar(.hidden, for: .navigationBar, .tabBar)
            .accessibilityAction(.escape) { dismiss() }
    }
}

#Preview("لديه تمارين") {
    ProfileView(store: .preview(workout: TrainingViewModel.preview(.summary).progress)).appEnvironment()
}
#Preview("قبل أول تمرين") { ProfileView(store: .preview()).appEnvironment() }
#Preview("بلا اسم وبلا خطة") { ProfileView(store: .emptyPreview).appEnvironment() }
#Preview("خط كبير جدًا") {
    ProfileView(store: .preview(workout: TrainingViewModel.preview(.summary).progress))
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
