import SwiftUI

/// Side by side normally. Stacked when the user picks an accessibility text size.
struct AdaptiveStack<Content: View>: View {
    var rowAlignment: VerticalAlignment = .center
    var columnAlignment: HorizontalAlignment = .leading
    var spacing: CGFloat = 12
    @ViewBuilder let content: Content

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        layout { content }
    }

    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: columnAlignment, spacing: spacing))
            : AnyLayout(HStackLayout(alignment: rowAlignment, spacing: spacing))
    }
}

#Preview("عادي") {
    AdaptiveStack {
        Text("سكوات")
        Text("3 مجموعات")
    }
    .appEnvironment()
}

#Preview("خط كبير جدًا") {
    AdaptiveStack {
        Text("سكوات")
        Text("3 مجموعات")
    }
    .appEnvironment()
    .dynamicTypeSize(.accessibility3)
}
