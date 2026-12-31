//
//  PausedScreen.swift  (watchOS)
//  شاشة ٥: متوقف
//

import SwiftUI

struct PausedScreen: View {
    let snapshot: SessionSnapshot
    let onResume: () -> Void
    let onSkip: () -> Void
    let onEnd: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            TopBar(
                leading: String(localized: "متوقف"),
                leadingColor: .white,
                leadingIcon: "pause.fill",
                trailing: String(localized: "\(ar(snapshot.reps)) من \(ar(snapshot.repsPerSet))")
            )
            Spacer(minLength: 0)
            Button("تابع", systemImage: "play.fill", action: onResume)
            .buttonStyle(PillButtonStyle(primary: true))
            .handGestureShortcut(.primaryAction)
            Button("تخطَّ التمرين", action: onSkip)
                .buttonStyle(PillButtonStyle(primary: false))
            Button("أنهِ", action: onEnd)
                .buttonStyle(PillButtonStyle(primary: false))
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("متوقف عند \(snapshot.reps) من \(snapshot.repsPerSet)")
    }
}

#Preview {
    PausedScreen(snapshot: .preview(.paused), onResume: {}, onSkip: {}, onEnd: {})
        .environment(\.layoutDirection, .rightToLeft)
}
