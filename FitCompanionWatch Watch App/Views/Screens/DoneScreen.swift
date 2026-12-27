//
//  DoneScreen.swift  (watchOS)
//  شاشة ٦: خلصت
//

import SwiftUI

struct DoneScreen: View {
    let snapshot: SessionSnapshot
    let onFinish: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            TopBar(
                leading: String(localized: "خلصت"),
                trailing: correctionsLabel(snapshot.corrections)
            )
            Spacer(minLength: 0)
            Image(systemName: "flame.fill")
                .font(.system(size: 30))
                .foregroundStyle(WatchTheme.orange)
                .accessibilityHidden(true)
            Text("\(ar(snapshot.goodReps)) من \(ar(snapshot.totalTarget))")
                .font(.title2.bold())
            Text("عدّة صحيحة")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
            Button("تم", action: onFinish)
                .buttonStyle(PillButtonStyle(primary: true))
                .handGestureShortcut(.primaryAction)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("خلصت التمرين. \(snapshot.goodReps) من \(snapshot.totalTarget) عدّة صحيحة. \(correctionsLabel(snapshot.corrections))")
    }
}

#Preview {
    DoneScreen(snapshot: .preview(.done), onFinish: {})
        .environment(\.layoutDirection, .rightToLeft)
}
