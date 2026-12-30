import SwiftUI

/// The team's logo on black, before the first screen of a new user.
struct SplashView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            Image(.appLogo)
                .resizable()
                .scaledToFit()
                .frame(width: 300, height: 300)
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)        // a tap reaches the screen under it
    }
}

extension View {
    /// Shows the logo for about a second, then fades into this screen.
    /// For the onboarding in `MyApp`, so it is only seen on the first launch.
    func splash() -> some View { modifier(SplashModifier()) }
}

private struct SplashModifier: ViewModifier {
    @State private var isShown = true
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn

    func body(content: Content) -> some View {
        content
            .overlay {
                if isShown && !isVoiceOverOn {      // a VoiceOver user goes straight to the first screen
                    SplashView()
                        .transition(.opacity)
                }
            }
            .task {
                try? await Task.sleep(for: .seconds(1))
                withAnimation(.easeOut(duration: 0.4)) { isShown = false }
            }
    }
}

#Preview("الشعار") { SplashView() }
#Preview("ثم شاشة البداية") { OnboardingFlowView().splash().appEnvironment() }
