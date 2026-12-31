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
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)

                // الاختيار يُقرأ من خاصية "محدّد" على الزر، فنخفي العلامة المرئية
                checkmark
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
            .frame(maxWidth: .infinity)
            .background(Color(.cardBackground), in: .rect(cornerRadius: .cardCorner))
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: .cardCorner).strokeBorder(Color.brand, lineWidth: 2)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// نفس علامة «اختر خطتك»: دائرة فارغة، وعلامة صح للمختار فقط
    private var checkmark: some View {
        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
            .font(Typography.title2)
            .foregroundStyle(isSelected ? Color.brand : Color.white.opacity(0.4))
    }
}

#Preview {
    VStack(spacing: 12) {
        OptionCard(title: "مبتدئ", subtitle: "أشرح لك كل حركة خطوة بخطوة", isSelected: true) {}
        OptionCard(title: "متوسط", subtitle: "أشرح الحركة أول مرة بس", isSelected: false) {}
    }
    .padding()
    .appEnvironment()
}
