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
                    .foregroundStyle(.secondary)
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
        // نفس أرقام خطوات الشرح: رقم أبيض كبير، 1 2 3
        Text(number.arabic)
            .font(Typography.title.weight(.heavy))
            .foregroundStyle(.white)
            .frame(minWidth: 40)
            .accessibilityHidden(true)
    }

    /// رسم النمط: نقطة لكل نقرة، وكبسولة للاهتزاز الطويل
    private var beatsView: some View {
        HStack(spacing: 6) {
            ForEach(Array(beats.enumerated()), id: \.offset) { _, beat in
                switch beat {
                case .tap, .thud:
                    Circle()
                        .fill(Color.brand)
                        .frame(width: 10, height: 10)
                case .long:
                    Capsule()
                        .fill(Color.brand)
                        .frame(width: 48, height: 10)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private var tryButton: some View {
        Button(action: onTry) {
            Label("جرّب", systemImage: "applewatch.radiowaves.left.and.right")
        }
        .smallButton()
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
        .background(Color(.cardBackground), in: .rect(cornerRadius: .cardCorner))
        .padding()
        .appEnvironment()
}
