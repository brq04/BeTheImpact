import SwiftUI

/// بطاقة اختيار (عنوان ووصف وعلامة صح) يُنتخب منها خيار واحد
struct OptionCard: View {
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(Typography.title3.weight(.bold))
                        .foregroundStyle(.white)
                    Text(subtitle)
                        .font(Typography.callout)
                        .foregroundStyle(.white.opacity(0.6))
                }

                Spacer(minLength: 0)

                // الاختيار يُقرأ من خاصية "محدّد" على الزر، فنخفي العلامة المرئية
                checkmark
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 24).fill(.white.opacity(0.06)))
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .strokeBorder(
                        isSelected ? Color.flameOrange : Color.white.opacity(0.1),
                        lineWidth: isSelected ? 2 : 1
                    )
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var checkmark: some View {
        Image(systemName: "checkmark")
            .font(Typography.footnote.weight(.bold))
            .foregroundStyle(isSelected ? Color.screenBackground : Color.white.opacity(0.4))
            .frame(width: 32, height: 32)
            .background(isSelected ? Color.flameOrange : Color.white.opacity(0.12), in: Circle())
    }
}

#Preview {
    VStack(spacing: 12) {
        OptionCard(title: "مبتدئ", subtitle: "أشرح لك كل حركة خطوة بخطوة", isSelected: true) {}
        OptionCard(title: "متوسط", subtitle: "أشرح الحركة أول مرة بس", isSelected: false) {}
    }
    .padding()
    .background(Color.screenBackground)
    .environment(\.layoutDirection, .rightToLeft)
}
