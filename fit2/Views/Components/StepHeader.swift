import SwiftUI

/// الشريط العلوي لشاشات الـ onboarding: زر الرجوع، رقم الخطوة مع شريط التقدّم، وزر الوصول
struct StepHeader: View {
    let step: Int
    let totalSteps: Int
    /// اسم الخطوة بعد الرقم (اختياري)
    var title: String?
    let onBack: () -> Void
    let onAccessibility: () -> Void

    var body: some View {
        HStack {
            // يتبدّل اتجاه السهم تلقائيًا مع اللغة (في العربي يشير لليمين)
            circleButton(systemName: "chevron.backward", label: "رجوع", action: onBack)

            Spacer()

            VStack(spacing: 8) {
                stepLabel
                    .font(Typography.footnote)
                    .foregroundStyle(.white.opacity(0.6))
                    .environment(\.locale, Locale(identifier: "ar"))

                progressBar
            }

            Spacer()

            circleButton(systemName: "figure.stand", label: "إعدادات الوصول", action: onAccessibility)
        }
    }

    // MARK: - Parts

    /// نص الخطوة، والأرقام تظهر بالعربية كما في التصميم
    @ViewBuilder
    private var stepLabel: some View {
        if let title {
            Text("الخطوة \(step) من \(totalSteps) · \(title)")
        } else {
            Text("الخطوة \(step) من \(totalSteps)")
        }
    }

    private var progressBar: some View {
        HStack(spacing: 6) {
            ForEach(1...totalSteps, id: \.self) { index in
                Capsule()
                    .fill(index <= step ? Color.flameOrange : Color.white.opacity(0.2))
                    .frame(width: 44, height: 4)
            }
        }
        .accessibilityHidden(true)
    }

    private func circleButton(
        systemName: String,
        label: LocalizedStringKey,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(Typography.title3)
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(Color.white.opacity(0.08), in: Circle())
        }
        .accessibilityLabel(label)
    }
}

#Preview {
    StepHeader(step: 1, totalSteps: 5, title: "مستواك", onBack: {}, onAccessibility: {})
        .padding()
        .background(Color.screenBackground)
        .environment(\.layoutDirection, .rightToLeft)
}
