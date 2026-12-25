import SwiftUI

/// شاشة مقدمة التجربة (الخطوة 4 من 5)
struct TrialIntroView: View {
    @State private var viewModel: TrialIntroViewModel
    /// حجم رقم الحلقة، يكبر ويصغر مع إعدادات الخط
    @ScaledMetric(relativeTo: .largeTitle) private var repNumberSize = 64

    init(viewModel: TrialIntroViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? TrialIntroViewModel())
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

                Text("جرّب \(viewModel.repCount) سكوات")
                    .font(Typography.title.weight(.bold))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 28)

                Text("دقيقة واحدة تتعرّف فيها على سير كل تمرين.")
                    .font(Typography.callout)
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.top, 12)

                repRing
                    .frame(maxWidth: .infinity)
                    .padding(.top, 32)

                stepsCard
                    .padding(.top, 24)

                Spacer()

                PrimaryButton(title: "ابدأ التجربة", action: viewModel.startTapped)
                SecondaryButton(title: "تخطَّ التجربة", action: viewModel.skipTapped)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 20)
        }
        .environment(\.layoutDirection, .rightToLeft)
        // الأرقام بالعربية كما في التصميم
        .environment(\.locale, Locale(identifier: "ar"))
    }

    // MARK: - Parts

    /// حلقة مقسّمة بعدد العدّات، والرقم في وسطها
    private var repRing: some View {
        ZStack {
            ForEach(0..<viewModel.repCount, id: \.self) { index in
                Circle()
                    .trim(
                        from: Double(index) / Double(viewModel.repCount) + 0.02,
                        to: Double(index + 1) / Double(viewModel.repCount) - 0.02
                    )
                    .stroke(.white.opacity(0.15), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }

            VStack(spacing: 4) {
                Text("\(viewModel.repCount)")
                    .font(.system(size: repNumberSize, weight: .heavy))
                    .foregroundStyle(.white)
                Text("عدّات")
                    .font(Typography.footnote)
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .frame(width: 190, height: 190)
        .accessibilityElement(children: .combine)
    }

    private var stepsCard: some View {
        SettingsCard {
            NumberedRow(number: 1, title: "شرح الحركة", subtitle: "الشرح نفسه الذي يسبق كل تمرين")
            NumberedRow(
                number: 2,
                title: "\(viewModel.repCount) عدّات",
                subtitle: "الكاميرا تعدّ، وأصحّح لك بالصوت"
            )
            NumberedRow(number: 3, title: "النتيجة", subtitle: "ما أتقنته، وما نحسّنه")
        }
    }
}

#Preview {
    TrialIntroView()
}
