//
//  CorrectionScreen.swift  (watchOS)
//  شاشة ٣: التصحيح (شاشة حمراء كاملة)
//

import SwiftUI

struct CorrectionScreen: View {
    let correction: Correction
    let snapshot: SessionSnapshot

    private var arrow: String {
        switch correction.cue {
        case .goLower: return "arrow.down"
        case .fixUp: return "arrow.up"
        default: return "exclamationmark"
        }
    }

    var body: some View {
        VStack(spacing: 4) {
            Text("تصحيح بالصوت")
                .font(.caption2.bold())
                .foregroundStyle(.white.opacity(0.85))
            Spacer(minLength: 0)
            Image(systemName: arrow)
                .font(.system(size: 40, weight: .heavy))
                .accessibilityHidden(true)
            Text(correction.text)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 0)
            Text("العدّة \(ar(snapshot.reps)) من \(ar(snapshot.repsPerSet))")
                .font(.footnote.bold())
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity)
                .background(.black.opacity(0.35), in: Capsule())
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Rectangle()
                .fill(WatchTheme.red.gradient)
                .padding(-20)
                .ignoresSafeArea()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("تصحيح: \(correction.text)")
    }
}

#Preview {
    CorrectionScreen(correction: .init(text: "انزل أكثر", cue: .goLower), snapshot: .preview(.counting))
        .containerBackground(WatchTheme.red.gradient, for: .navigation)
        .environment(\.layoutDirection, .rightToLeft)
}
