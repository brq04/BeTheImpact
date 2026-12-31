import SwiftUI

/// The round glass button at the top of a screen: back, close, accessibility settings.
/// It has only a symbol, so VoiceOver reads `label`.
struct RoundButton: View {
    let symbol: String
    let label: LocalizedStringKey
    let action: () -> Void

    @ScaledMetric(relativeTo: .title3) private var scaledSize: CGFloat = 44
    private var size: CGFloat { min(max(scaledSize, 44), 64) }      // never smaller than a finger, never wider than the row

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: size, height: size)
                .background(.ultraThinMaterial, in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

#Preview {
    HStack {
        RoundButton(symbol: "chevron.backward", label: "رجوع", action: {})
        RoundButton(symbol: "xmark", label: "إغلاق", action: {})
        RoundButton(symbol: "figure.stand", label: "إعدادات الوصول", action: {})
    }
    .padding()
    .appEnvironment()
}
