//
//  ReadyScreen.swift  (watchOS)
//  شاشة ١: جاهز
//

import SwiftUI

struct ReadyScreen: View {
    let snapshot: SessionSnapshot
    let onStart: () -> Void
    let onSkip: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            Spacer(minLength: 0)
            Image(systemName: "flame.fill")
                .font(.system(size: 34))
                .foregroundStyle(WatchTheme.orange)
                .accessibilityHidden(true)
            Text(snapshot.exerciseName)
                .font(.title3.bold())
            Text("\(ar(snapshot.totalSets)) مجموعات × \(ar(snapshot.repsPerSet))")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
            Button("ابدأ", action: onStart)
                .buttonStyle(PillButtonStyle(primary: true))
                .handGestureShortcut(.primaryAction)
                .accessibilityHint("يبدأ التمرين. الساعة بتهتز مع كل تكرار")
            Button("تخطَّ التمرين", action: onSkip)
                .buttonStyle(PillButtonStyle(primary: false))
                .accessibilityHint("ينتقل إلى تمرين ثاني من خطتك")
        }
        .accessibilityElement(children: .contain)
    }
}

#Preview {
    ReadyScreen(snapshot: .preview(.ready), onStart: {}, onSkip: {})
        .environment(\.layoutDirection, .rightToLeft)
}
