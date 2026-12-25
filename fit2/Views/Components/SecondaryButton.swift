import SwiftUI

/// زر نصي ثانوي أسفل الزر الرئيسي
struct SecondaryButton: View {
    let title: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .font(Typography.headline)
            .foregroundStyle(Color.flameOrange)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
    }
}
