import SwiftUI

/// الزر البرتقالي الرئيسي أسفل الشاشات
struct PrimaryButton: View {
    let title: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Typography.headline.weight(.bold))
                .foregroundStyle(Color.screenBackground)
                .frame(maxWidth: .infinity)
                .frame(height: 64)
                .background(
                    LinearGradient(
                        colors: [Color.buttonGradientTop, Color.buttonGradientBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    in: Capsule()
                )
                .shadow(color: Color.flameOrange.opacity(0.35), radius: 16, y: 6)
        }
    }
}

#Preview {
    PrimaryButton(title: "التالي") {}
        .padding()
        .background(Color.screenBackground)
        .environment(\.layoutDirection, .rightToLeft)
}
