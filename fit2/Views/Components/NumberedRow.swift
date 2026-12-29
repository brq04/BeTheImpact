import SwiftUI

/// صف مرقّم: رقم في دائرة، عنوان ووصف (يوضع داخل SettingsCard)
struct NumberedRow: View {
    let number: Int
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey

    var body: some View {
        HStack(spacing: 16) {
            Text("\(number)")
                .font(Typography.subheadline.weight(.bold))
                .foregroundStyle(Color.flameOrange)
                .frame(width: 40, height: 40)
                .background(Color.flameOrange.opacity(0.2), in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(Typography.headline.weight(.bold))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(Typography.subheadline)
                    .foregroundStyle(.white.opacity(0.6))
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .accessibilityElement(children: .combine)
    }
}
