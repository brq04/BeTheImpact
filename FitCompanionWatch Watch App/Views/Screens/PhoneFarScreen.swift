//
//  PhoneFarScreen.swift  (watchOS)
//  شاشة ٧: الجوال بعيد
//

import SwiftUI

struct PhoneFarScreen: View {
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            Spacer(minLength: 0)
            Image(systemName: "iphone.slash")
                .font(.system(size: 30))
                .foregroundStyle(WatchTheme.orange)
                .accessibilityHidden(true)
            Text("الجوال بعيد")
                .font(.headline)
            Text("قرّبي الجوال، وهو يعدّ معك بالصوت")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button("تم", action: onDismiss)
                .buttonStyle(PillButtonStyle(primary: false))
                .handGestureShortcut(.primaryAction)
        }
        .accessibilityElement(children: .contain)
    }
}

#Preview {
    PhoneFarScreen(onDismiss: {})
        .environment(\.layoutDirection, .rightToLeft)
}
