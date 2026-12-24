import SwiftUI

/// A small glass capsule with an icon and one short line.
struct InfoChip: View {
    let text: String
    let symbol: String
    var color: Color = .white

    var body: some View {
        Label(text, systemImage: symbol)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial, in: .capsule)
    }
}

#Preview {
    VStack(spacing: 12) {
        InfoChip(text: "العدّ متوقف", symbol: "pause.fill")
        InfoChip(text: "أوجّهك بالنغمة والصوت", symbol: "speaker.wave.2.fill", color: Color(.softCream))
    }
    .padding()
    .appEnvironment()
}
