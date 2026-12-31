import SwiftUI

/// شعار التطبيق (مدربي) بحركة تنفّس هادئة
struct AppLogoView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var viewModel = LogoViewModel()

    var body: some View {
        Image(.appLogo)
            .resizable()
            .scaledToFit()
            .frame(width: 300, height: 300)
            .scaleEffect(viewModel.isBreathing ? 1.03 : 0.98)
            // الشعار رمز بدون اسم، فنقول اسم التطبيق صراحة
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("شعار التطبيق، واسمه مدربي")
            .accessibilityAddTraits(.isImage)
            .onAppear { viewModel.startBreathing(reduceMotion: reduceMotion) }
    }
}

#Preview {
    ZStack {
        Color.screenBackground.ignoresSafeArea()
        AppLogoView()
    }
}
