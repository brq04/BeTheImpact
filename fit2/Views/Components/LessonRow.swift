import SwiftUI

/// صف درس: رقم، عنوان ووصف مع رسم النمط، وزر "جرّب".
/// بدون خلفية خاصة، يوضع داخل بطاقة تجمع عدة صفوف.
struct LessonRow: View {
    let number: Int
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    let beats: [HapticBeat]
    /// ما يقوله VoiceOver للزر، يحدد أي اهتزاز سيُجرَّب
    let tryLabel: LocalizedStringKey
    let onTry: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            numberBadge

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(Typography.headline.weight(.bold))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(Typography.subheadline)
                    .foregroundStyle(.white.opacity(0.6))
                beatsView
                    .padding(.top, 4)
            }

            Spacer(minLength: 0)

            tryButton
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Parts

    private var numberBadge: some View {
        // الأرقام بالعربية كما في التصميم، وبالإنجليزي تتبع لغة الجهاز
        Text("\(number)")
            .font(Typography.subheadline.weight(.bold))
            .foregroundStyle(Color.flameOrange)
            .environment(\.locale, .appDigits)
            .frame(width: 40, height: 40)
            .background(Color.flameOrange.opacity(0.2), in: Circle())
            .accessibilityHidden(true)
    }

    /// رسم النمط: نقطة لكل نقرة، وكبسولة للاهتزاز الطويل
    private var beatsView: some View {
        HStack(spacing: 6) {
            ForEach(Array(beats.enumerated()), id: \.offset) { _, beat in
                switch beat {
                case .tap, .thud:
                    Circle()
                        .fill(Color.flameOrange)
                        .frame(width: 10, height: 10)
                case .long:
                    Capsule()
                        .fill(Color.flameOrange)
                        .frame(width: 48, height: 10)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private var tryButton: some View {
        Button(action: onTry) {
            Label("جرّب", systemImage: "iphone.radiowaves.left.and.right")
                .font(Typography.subheadline.weight(.bold))
                .foregroundStyle(Color.flameOrange)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(.white.opacity(0.08), in: Capsule())
                .overlay(Capsule().strokeBorder(.white.opacity(0.1), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tryLabel)
        .accessibilityHint("يشغّل الاهتزاز لتحسّ به")
    }
}

#Preview {
    LessonRow(
        number: 2,
        title: "عدّة خاطئة، أعدها",
        subtitle: "نقرتان متتاليتان",
        beats: [.tap, .tap],
        tryLabel: "جرّب اهتزاز عدّة خاطئة"
    ) {}
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 28))
        .padding()
        .background(Color.screenBackground)
        .environment(\.layoutDirection, .rightToLeft)
}
