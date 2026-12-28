import SwiftUI

extension View {
    /// A solid bar at the bottom of a screen that holds one button,
    /// so the cards of the screen do not show through or behind it.
    func bottomButtonBar<Bar: View>(@ViewBuilder _ bar: () -> Bar) -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            bar()
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.screenBackground)
                .overlay(alignment: .top) { Divider() }
        }
    }
}
