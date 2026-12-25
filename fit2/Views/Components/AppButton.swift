import SwiftUI

/// The app's full-width button. Orange when primary, dark when secondary.
struct AppButton: View {
    enum Kind {
        case primary
        case secondary
    }

    let title: String
    var symbol: String? = nil
    var kind: Kind = .primary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            label
                .font(.headline)
                .foregroundStyle(kind == .primary ? Color.black : Color.white)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
        .tint(kind == .primary ? Color.brand : Color(.secondaryFill))
    }

    @ViewBuilder
    private var label: some View {
        if let symbol {
            Label(title, systemImage: symbol)
        } else {
            Text(title)
        }
    }
}

#Preview {
    VStack(spacing: 8) {
        AppButton(title: "تابع", symbol: "play.fill", action: {})
        AppButton(title: "أعد المجموعة", symbol: "arrow.counterclockwise", kind: .secondary, action: {})
    }
    .padding()
    .appEnvironment()
}
