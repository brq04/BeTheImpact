//
//  DoneScreen.swift  (watchOS)
//  شاشة ٦: أنهيت
//

import SwiftUI

struct DoneScreen: View {
    let snapshot: SessionSnapshot
    let onFinish: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            TopBar(
                leading: String(localized: "أنهيت"),
                trailing: correctionsLabel(snapshot.corrections)
            )
            Spacer(minLength: 0)
            Kettlebell()
            Text("\(ar(snapshot.goodReps)) من \(ar(snapshot.totalReps))")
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
        .accessibilityLabel("أنهيت التمرين. \(snapshot.goodReps) من \(snapshot.totalReps) عدّة صحيحة. \(correctionsLabel(snapshot.corrections))")
    }
}

#Preview {
    DoneScreen(snapshot: .preview(.done), onFinish: {})
        .environment(\.layoutDirection, .rightToLeft)
}
