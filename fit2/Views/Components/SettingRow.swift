import SwiftUI

/// صف إعداد: أيقونة، عنوان ووصف، وعنصر تحكّم في الطرف
struct SettingRow<Trailing: View>: View {
    let symbol: String
    let color: Color
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    private let trailing: Trailing

    init(
        symbol: String,
        color: Color,
        title: LocalizedStringKey,
        subtitle: LocalizedStringKey,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.symbol = symbol
        self.color = color
        self.title = title
        self.subtitle = subtitle
        self.trailing = trailing()
    }

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: symbol)
                .font(Typography.callout.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(color, in: RoundedRectangle(cornerRadius: 10))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(Typography.headline)
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(Typography.footnote)
                    .foregroundStyle(.white.opacity(0.6))
            }

            Spacer(minLength: 12)

            trailing
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        // VoiceOver يقرأ الصف كله مرة وحدة: العنوان ثم الوصف ثم حالة التبديل
        .accessibilityElement(children: .combine)
    }
}
