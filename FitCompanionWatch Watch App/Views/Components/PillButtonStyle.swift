//
//  PillButtonStyle.swift  (watchOS)
//  Full-width capsule button: orange for the primary action, gray otherwise.
//

import SwiftUI

struct PillButtonStyle: ButtonStyle {
    var primary: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(primary ? Color.black : Color.white)
            .frame(maxWidth: .infinity, minHeight: 40)
            .background(primary ? WatchTheme.orange : WatchTheme.card, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
