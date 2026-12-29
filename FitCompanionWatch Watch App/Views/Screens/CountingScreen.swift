//
//  CountingScreen.swift  (watchOS)
//  شاشة ٢: العدّ
//

import SwiftUI

struct CountingScreen: View {
    let snapshot: SessionSnapshot
    let heartRate: Int?
    let onPause: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            TopBar(
                leading: String(localized: "المجموعة \(ar(snapshot.set))/\(ar(snapshot.totalSets))"),
                trailing: heartRate.map { ar($0) },
                trailingIcon: heartRate == nil ? nil : "heart.fill"
            )
            ProgressRing(progress: Double(snapshot.reps) / Double(max(snapshot.repsPerSet, 1))) {
                VStack(spacing: -4) {
                    Text(ar(snapshot.reps))
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .contentTransition(.numericText())
                    Text("من \(ar(snapshot.repsPerSet))")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: 104, maxHeight: 104)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(snapshot.reps) من \(snapshot.repsPerSet)، المجموعة \(snapshot.set) من \(snapshot.totalSets)")
            .accessibilityAddTraits(.updatesFrequently)
            Spacer(minLength: 0)
            Button("وقّف", systemImage: "pause.fill", action: onPause)
            .buttonStyle(PillButtonStyle(primary: false))
            .handGestureShortcut(.primaryAction)
        }
    }
}

#Preview {
    CountingScreen(snapshot: .preview(.counting), heartRate: 128, onPause: {})
        .environment(\.layoutDirection, .rightToLeft)
}
