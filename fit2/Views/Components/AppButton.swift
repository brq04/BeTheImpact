import SwiftUI

/// The app's full-width button. Orange when primary, dark when secondary.
struct AppButton: View {
    enum Kind {
        case primary
        case secondary
    }

    private let title: Text
    private var spokenTitle: String?       // تعديل: نفس العنوان، بس أسماء التمارين فيه بالإنقليزي لـ VoiceOver
    private let symbol: String?
    private let kind: Kind
    private let action: () -> Void

    /// A button titled by a text written in the code. The text is translated.
    init(title: LocalizedStringKey, symbol: String? = nil, kind: Kind = .primary, action: @escaping () -> Void) {
        self.title = Text(title)
        self.symbol = symbol
        self.kind = kind
        self.action = action
    }

    /// A button titled by a text that is already translated, for example one a view model made.
    init(verbatim title: String, symbol: String? = nil, kind: Kind = .primary, action: @escaping () -> Void) {
        self.title = Text(verbatim: title)
        self.spokenTitle = title.spokenNames
        self.symbol = symbol
        self.kind = kind
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            label
                .font(.headline)
                .foregroundStyle(kind == .primary ? Color.black : Color.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 3)      // 56 points tall, easier to hit than the system's 50
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
        .tint(kind == .primary ? Color.brand : Color(.secondaryFill))
        .accessibilityLabel(spokenTitle.map { Text(verbatim: $0) } ?? title)
    }

    @ViewBuilder
    private var label: some View {
        if let symbol {
            Label { title } icon: { Image(systemName: symbol) }
        } else {
            title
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
