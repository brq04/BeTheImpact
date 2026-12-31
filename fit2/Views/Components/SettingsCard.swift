import SwiftUI

/// بطاقة تجمع صفوف الإعدادات بخطوط فاصلة بينها
struct SettingsCard<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            Group(subviews: content) { subviews in
                ForEach(subviews) { subview in
                    subview
                    if subview.id != subviews.last?.id {
                        Divider()
                    }
                }
            }
        }
        .background(Color(.cardBackground), in: .rect(cornerRadius: .cardCorner))
    }
}
