//
//  Kettlebell.swift  (watchOS)
//  The app's mark, without the name. Decoration only.
//

import SwiftUI

struct Kettlebell: View {
    /// The height when there is room for it. On a small watch it shrinks, so the buttons are never cut off.
    var maxHeight: CGFloat = 42

    var body: some View {
        Image(.kettlebell)
            .resizable()
            .scaledToFit()
            .frame(maxHeight: maxHeight)
            .foregroundStyle(WatchTheme.orange)
            .accessibilityHidden(true)
    }
}

#Preview {
    Kettlebell()
}
