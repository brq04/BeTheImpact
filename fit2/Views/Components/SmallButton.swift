import SwiftUI

extension View {
    /// The look of every small button inside a card or a row: a grey capsule with white text.
    func smallButton() -> some View {
        font(.callout.weight(.bold))
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .tint(.white)
    }
}

#Preview {
    HStack {
        Button("الشرح", action: {})
        Button { } label: { Label("جرّب", systemImage: "applewatch.radiowaves.left.and.right") }
    }
    .smallButton()
    .padding()
    .appEnvironment()
}
