import SwiftUI

/// صف معلومة: أيقونة برتقالية ونص (يوضع داخل SettingsCard)
struct InfoRow: View {
    let text: LocalizedStringKey
    let symbol: String

    var body: some View {
        Label {
            Text(text)
                .font(Typography.callout)
                .foregroundStyle(.white)
        } icon: {
            Image(systemName: symbol)
                .foregroundStyle(Color.flameOrange)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
