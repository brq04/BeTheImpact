import SwiftUI

/// الواجهة الجذرية للتطبيق: تحتضن التنقّل بين الشاشات
struct OnboardingFlowView: View {
    @State private var viewModel: RootViewModel

    /// تُستدعى لما يخلّص المستخدم الـ onboarding (أو يتخطّى التجربة)
    init(onFinish: @escaping () -> Void = {}) {
        _viewModel = State(initialValue: RootViewModel(onFinish: onFinish))
    }

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            OnboardingView(
                viewModel: OnboardingViewModel(
                    onStart: viewModel.showLevel,
                    onAccessibility: viewModel.showAccessibility
                )
            )
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .level:
                    LevelView(
                        viewModel: LevelViewModel(
                            currentStep: viewModel.step(for: .level),
                            totalSteps: viewModel.totalSteps,
                            onNext: viewModel.levelSelected,
                            onBack: viewModel.goBack,
                            onAccessibility: viewModel.showAccessibility
                        )
                    )
                    .toolbar(.hidden, for: .navigationBar)
                case .vibration:
                    VibrationLessonView(
                        viewModel: VibrationLessonViewModel(
                            onContinue: viewModel.showCamera,
                            onBack: viewModel.goBack,
                            onAccessibility: viewModel.showAccessibility
                        )
                    )
                    .toolbar(.hidden, for: .navigationBar)
                case .camera:
                    CameraPermissionView(
                        viewModel: CameraPermissionViewModel(
                            currentStep: viewModel.step(for: .camera),
                            totalSteps: viewModel.totalSteps,
                            onContinue: viewModel.showTrialIntro,
                            onBack: viewModel.goBack,
                            onAccessibility: viewModel.showAccessibility
                        )
                    )
                    .toolbar(.hidden, for: .navigationBar)
                case .trialIntro:
                    TrialIntroView(
                        viewModel: TrialIntroViewModel(
                            currentStep: viewModel.step(for: .trialIntro),
                            totalSteps: viewModel.totalSteps,
                            onStart: viewModel.startTrial,
                            onSkip: viewModel.finish,
                            onBack: viewModel.goBack,
                            onAccessibility: viewModel.showAccessibility
                        )
                    )
                    .toolbar(.hidden, for: .navigationBar)
                case .accessibility:
                    AccessibilityView(
                        viewModel: AccessibilityViewModel(
                            onDone: viewModel.goBack,
                            onBack: viewModel.goBack
                        )
                    )
                    .toolbar(.hidden, for: .navigationBar)
                }
            }
        }
        .fullScreenCover(isPresented: $viewModel.isTrialPresented) {
            TrainingView(viewModel: viewModel.trial,
                         onFinish: viewModel.finishTrial,
                         onLeave: viewModel.finishTrial)
                .appEnvironment()
        }
    }
}

#Preview {
    OnboardingFlowView()
}
