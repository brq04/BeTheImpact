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
            RoundButton(symbol: "chevron.backward", label: "رجوع", action: onBack)

            Spacer()

            VStack(spacing: 8) {
                stepLabel
                    .font(Typography.footnote)
                    .foregroundStyle(.secondary)

                progressBar
            }

            Spacer()

            RoundButton(symbol: "figure.stand", label: "إعدادات الوصول", action: onAccessibility)
        }
    }

    // MARK: - Parts

    /// نص الخطوة، بأرقام 1 2 3 مثل بقية التطبيق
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
                    .fill(index <= step ? Color.brand : Color.white.opacity(0.2))
                    .frame(width: 44, height: 4)
            }
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    StepHeader(step: 1, totalSteps: 5, title: "مستواك", onBack: {}, onAccessibility: {})
        .padding()
        .appEnvironment()
}
