import SwiftUI

/// شعار التطبيق (مدربي) مع توهّج برتقالي خفيف وحركة تنفّس هادئة
struct AppLogoView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var viewModel = LogoViewModel()

    var body: some View {
        ZStack {
            glow

            Image(.appLogo)
                .resizable()
                .scaledToFit()
                .frame(width: 300, height: 300)
                .scaleEffect(viewModel.isBreathing ? 1.03 : 0.98)
        }
        .frame(width: 320, height: 320)
        // الشعار صورة فيها اسم التطبيق، فنقول اسمه صراحة
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("شعار التطبيق، واسمه مدربي")
        .accessibilityAddTraits(.isImage)
        .onAppear { viewModel.startBreathing(reduceMotion: reduceMotion) }
    }

    // MARK: - Parts

    private var glow: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [Color.flameOrange.opacity(0.35), Color.flameOrange.opacity(0)],
                    center: .center,
                    startRadius: 10,
                    endRadius: 160
                )
            )
            .scaleEffect(viewModel.isBreathing ? 1.08 : 0.94)
    }
}

#Preview {
    ZStack {
        Color.screenBackground.ignoresSafeArea()
        AppLogoView()
    }
}
