//
//  RestScreen.swift  (watchOS)
//  شاشة ٤: الراحة
//

import SwiftUI

struct RestScreen: View {
    let snapshot: SessionSnapshot
    let onSkip: () -> Void

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let remaining = max(0, Int((snapshot.restEndsAt ?? context.date).timeIntervalSince(context.date).rounded(.up)))
            VStack(spacing: 6) {
                TopBar(
                    leading: String(localized: "راحة"),
                    trailing: String(localized: "بعدها \(ar(min(snapshot.set + 1, snapshot.totalSets)))/\(ar(snapshot.totalSets))")
                )
                ProgressRing(progress: Double(remaining) / Double(max(snapshot.restDuration, 1))) {
                    VStack(spacing: -4) {
                        Text(ar(remaining))
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .contentTransition(.numericText(countsDown: true))
                        Text("ثانية")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: 96, maxHeight: 96)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("راحة، باقي \(remaining) ثانية")
                Text("بنبّهك قبل النهاية بـ 10 ثواني")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Button("تخطّي الراحة", action: onSkip)
                    .buttonStyle(PillButtonStyle(primary: false))
            }
        }
    }
}

#Preview {
    RestScreen(snapshot: .preview(.rest), onSkip: {})
        .environment(\.layoutDirection, .rightToLeft)
}
