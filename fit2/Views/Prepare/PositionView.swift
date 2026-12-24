import SwiftUI

/// Where to put the phone and where to stand, before the workout starts.
struct PositionView: View {
    let onReady: () -> Void

    // Temporary text. The camera will say it live: "اقتربت، تراجع خطوة أخرى".
    var guidance = "تراجع حتى يظهر جسمك كاملًا"

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                VStack(spacing: 0) {
                    row("iphone", "أسند الجوال", "على الجدار أو طاولة، والشاشة باتجاهك.")
                    Divider()
                    row("figure.stand", "تراجع خطوتين أو ثلاثًا", "حتى يظهر جسمك من رأسك إلى قدميك.")
                    Divider()
                    row("speaker.wave.2.fill", "اتبع النغمة", "ترتفع كلما اقتربت من المكان الصحيح.")
                }
                .background(Color(.cardBackground), in: .rect(cornerRadius: 22))

                VStack(spacing: 20) {
                    RadarFigure()
                    Text(guidance)
                        .font(.headline)
                        .foregroundStyle(Color.brand)
                        .multilineTextAlignment(.center)
                }
            }
            .padding()
        }
        .navigationTitle("خذ موضعك")
        .safeAreaInset(edge: .bottom) {
            AppButton(title: "أنا جاهز، انتقل إلى الشرح", action: onReady)
                .padding()
        }
    }

    private func row(_ symbol: String, _ title: String, _ detail: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.headline)
                .foregroundStyle(Color.brand)
                .frame(minWidth: 40, minHeight: 40)
                .background(Color.brand.opacity(0.18), in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding()
        .accessibilityElement(children: .combine)
    }
}

#Preview("خذ موضعك") {
    NavigationStack { PositionView(onReady: {}) }
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    NavigationStack { PositionView(onReady: {}) }
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
