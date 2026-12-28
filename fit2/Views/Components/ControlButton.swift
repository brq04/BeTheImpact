import SwiftUI

/// A round workout control with a short caption under it.
/// The main one is white: orange would sit next to the green of a correct rep.
struct ControlButton: View {
    let title: LocalizedStringKey        // read by VoiceOver
    let caption: LocalizedStringKey      // short visible word
    let symbol: String
    var hint: LocalizedStringKey = ""    // read by VoiceOver after the title
    var isPrimary = false
    let action: () -> Void

    @ScaledMetric(relativeTo: .title3) private var regularSize: CGFloat = 52
    @ScaledMetric(relativeTo: .title) private var primarySize: CGFloat = 72

    /// Grows with the text size, up to what fits three in a row.
    private var size: CGFloat { isPrimary ? min(primarySize, 104) : min(regularSize, 76) }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: symbol)
                    .font(isPrimary ? .title : .title3)
                    .foregroundStyle(isPrimary ? Color.black : Color.white)
                    .frame(width: size, height: size)
                    .background(isPrimary ? AnyShapeStyle(Color.white) : AnyShapeStyle(.ultraThinMaterial),
                                in: .circle)
                Text(caption)
                    .font(.callout.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityHint(hint)
    }
}

#Preview {
    HStack(alignment: .bottom, spacing: 20) {
        ControlButton(title: "أعد المجموعة", caption: "أعد", symbol: "arrow.counterclockwise", action: {})
        ControlButton(title: "أوقف مؤقتًا", caption: "أوقف", symbol: "pause.fill", isPrimary: true, action: {})
        ControlButton(title: "تخطَّ التمرين", caption: "تخطَّ", symbol: "forward.end.fill", action: {})
    }
    .padding()
    .appEnvironment()
}
