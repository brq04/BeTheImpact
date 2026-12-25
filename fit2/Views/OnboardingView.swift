import SwiftUI

/// شاشة الترحيب الأخيرة في الـ onboarding
struct OnboardingView: View {
    @State private var viewModel: OnboardingViewModel

    @MainActor
    init(viewModel: OnboardingViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? OnboardingViewModel())
    }

    var body: some View {
        ZStack {
            Color.screenBackground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                accessibilityCircleButton
                    .padding(.bottom, 28)

                Text("مدرّبك في جوالك")
                    .font(Typography.subheadline.weight(.bold))
                    .foregroundStyle(Color.flameOrange)

                Text("تمرّن صح،\nوأنا أعدّ معك")
                    .font(Typography.largeTitle.weight(.heavy))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 8)

                Text("أعدّ معك، وأقول لك وش تعدّل بالصوت والاهتزاز.")
                    .font(Typography.callout)
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.top, 12)

                Spacer()

                AppLogoView()
                    .frame(maxWidth: .infinity)

                Spacer()

                pageDots
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 20)

                PrimaryButton(title: "يلّا نبدأ", action: viewModel.startTapped)

                Button(action: viewModel.accessibilityTapped) {
                    Label("إعدادات الوصول", systemImage: "figure.stand")
                        .font(Typography.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 16)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 20)
        }
        .environment(\.layoutDirection, .rightToLeft)
        .task { await viewModel.onAppear() }
    }

    // MARK: - Parts

    private var accessibilityCircleButton: some View {
        Button(action: viewModel.accessibilityTapped) {
            Image(systemName: "figure.stand")
                .font(Typography.title3)
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(Color.white.opacity(0.08), in: Circle())
        }
        .accessibilityLabel("إعدادات الوصول")
    }

    private var pageDots: some View {
        HStack(spacing: 6) {
            ForEach(0..<viewModel.pageCount, id: \.self) { index in
                if index == viewModel.currentPage {
                    Capsule().fill(Color.flameOrange).frame(width: 28, height: 8)
                } else {
                    Circle().fill(.white.opacity(0.25)).frame(width: 8, height: 8)
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement()
        .accessibilityLabel("الصفحة \(viewModel.currentPage + 1) من \(viewModel.pageCount)")
    }
}

#Preview {
    OnboardingView()
}
