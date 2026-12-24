import SwiftUI

/// A round workout control with a short caption under it.
struct ControlButton: View {
    let title: String        // read by VoiceOver
    let caption: String      // short visible word
    let symbol: String
    var isPrimary = false
    let action: () -> Void

    @ScaledMetric(relativeTo: .title3) private var regularSize: CGFloat = 52
    @ScaledMetric(relativeTo: .title) private var primarySize: CGFloat = 72

    private var size: CGFloat { isPrimary ? primarySize : regularSize }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: symbol)
                    .font(isPrimary ? .title : .title3)
                    .foregroundStyle(isPrimary ? Color.black : Color.white)
                    .frame(width: size, height: size)
                    .background(isPrimary ? AnyShapeStyle(Color.brand) : AnyShapeStyle(.ultraThinMaterial),
                                in: .circle)
                Text(caption)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

#Preview {
    HStack(alignment: .bottom, spacing: 20) {
        ControlButton(title: "أعد المجموعة", caption: "أعد", symbol: "arrow.counterclockwise", action: {})
        ControlButton(title: "إيقاف مؤقت", caption: "أوقف", symbol: "pause.fill", isPrimary: true, action: {})
        ControlButton(title: "تخطَّ التمرين", caption: "تخطَّ", symbol: "forward.end.fill", action: {})
    }
    .padding()
    .appEnvironment()
}
