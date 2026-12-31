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
                RoundButton(symbol: "figure.stand", label: "إعدادات الوصول", action: viewModel.accessibilityTapped)
                    .padding(.bottom, 28)

                Text("مدرّبك في جوالك")
                    .font(Typography.subheadline.weight(.bold))
                    .foregroundStyle(Color.brand)

                Text("تمرّن صح،\nوأنا أعدّ معك")
                    .font(Typography.largeTitle.weight(.heavy))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 8)

                Text("أعدّ معك، وأقول لك وش تعدّل بالصوت والاهتزاز.")
                    .font(Typography.body)
                    .foregroundStyle(.secondary)
                    .padding(.top, 12)

                Spacer()

                AppLogoView()
                    .frame(maxWidth: .infinity)

                Spacer()

                // تعديل: شلنا نقاط الصفحات (كانت ثابتة على الصفحة ٣ وما تتحرك).

                VStack(spacing: 8) {
                    AppButton(title: "يلّا نبدأ", action: viewModel.startTapped)
                    AppButton(title: "إعدادات الوصول", symbol: "figure.stand", kind: .secondary,
                              action: viewModel.accessibilityTapped)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 20)
        }
        .task { await viewModel.onAppear() }
    }
}

#Preview {
    OnboardingView()
        .appEnvironment()
}
