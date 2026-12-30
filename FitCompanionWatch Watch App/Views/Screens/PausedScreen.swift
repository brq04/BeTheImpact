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
            ProgressRing(progress: 1, color: Color(white: 0.45), lineWidth: 7) {
                Image(systemName: "pause.fill")
                    .font(.system(size: 26))
            }
            .frame(maxWidth: 66, maxHeight: 66)
            .accessibilityHidden(true)
            Spacer(minLength: 0)
            Button("كمّل", systemImage: "play.fill", action: onResume)
            .buttonStyle(PillButtonStyle(primary: true))
            .handGestureShortcut(.primaryAction)
            Button("تخطَّ التمرين", action: onSkip)
                .buttonStyle(PillButtonStyle(primary: false))
            Button("إنهاء", action: onEnd)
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
