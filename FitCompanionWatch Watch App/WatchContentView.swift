//
//  WatchContentView.swift  (watchOS)
//  يختار الشاشة المناسبة حسب حالة الجلسة اللي توصل من الجوال.
//  الشاشات نفسها في WatchScreens.swift
//

import SwiftUI

struct WatchContentView: View {
    @StateObject private var workout = WorkoutManager()
    @ObservedObject private var link = WatchSessionManager.shared

    var body: some View {
        NavigationStack {
            currentScreen
                .padding(.horizontal, 4)
                .containerBackground(background, for: .navigation)
                .toolbar(.hidden, for: .navigationBar)
        }
        .environment(\.layoutDirection, .rightToLeft)
        .animation(.easeInOut(duration: 0.2), value: screenID)
        .onAppear(perform: setup)
        .onChange(of: link.snapshot.phase) { _, phase in
            syncWorkout(with: phase)
        }
    }

    // MARK: اختيار الشاشة

    @ViewBuilder
    private var currentScreen: some View {
        if link.phoneFar {
            PhoneFarScreen { link.dismissPhoneFar() }
        } else if let correction = link.correction {
            CorrectionScreen(correction: correction, snapshot: link.snapshot)
        } else {
            switch link.snapshot.phase {
            case .ready:
                ReadyScreen(snapshot: link.snapshot) { link.send(.start) }
            case .counting:
                CountingScreen(snapshot: link.snapshot, heartRate: heartRate) { link.send(.pause) }
            case .rest:
                RestScreen(snapshot: link.snapshot) { link.send(.skipRest) }
            case .paused:
                PausedScreen(snapshot: link.snapshot,
                             onResume: { link.send(.resume) },
                             onEnd: { link.send(.end) })
            case .done:
                DoneScreen(snapshot: link.snapshot) { link.send(.finish) }
            }
        }
    }

    /// شاشة التصحيح خلفيتها حمراء كاملة، والباقي أسود
    private var background: AnyGradient {
        link.correction != nil && !link.phoneFar ? WatchTheme.red.gradient : Color.black.gradient
    }

    /// معرّف للشاشة الحالية (للأنيميشن بين الشاشات)
    private var screenID: String {
        if link.phoneFar { return "far" }
        if link.correction != nil { return "correction" }
        return link.snapshot.phase.rawValue
    }

    private var heartRate: Int? {
        workout.running && workout.heartRate > 0 ? Int(workout.heartRate) : nil
    }

    // MARK: أفعال

    private func setup() {
        link.activate()
        workout.requestAuthorization()
        workout.onHeartRate = { bpm in
            WatchSessionManager.shared.sendHeartRate(bpm)
        }
    }

    /// جلسة HealthKit تخلي التطبيق شغّال (ويهتز) حتى لو نزلت اليد
    private func syncWorkout(with phase: SessionPhase) {
        switch phase {
        case .counting, .rest, .paused:
            if !workout.running { workout.start() }
        case .ready:
            if workout.running { workout.stop() }
        case .done:
            break
        }
    }
}

#Preview {
    WatchContentView()
}
