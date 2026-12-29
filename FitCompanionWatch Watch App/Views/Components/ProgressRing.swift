//
//  ProgressRing.swift  (watchOS)
//  Circular progress ring with custom content in the center.
//

import SwiftUI

struct ProgressRing<Center: View>: View {
    var progress: Double
    var color: Color = WatchTheme.orange
    var lineWidth: CGFloat = 9
    @ViewBuilder var center: Center

    var body: some View {
        ZStack {
            Circle()
                .stroke(WatchTheme.track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.3), value: progress)
            center
        }
    }
}
