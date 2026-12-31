//
//  WatchWorkoutViewModel.swift  (watchOS)
//  ViewModel for the watch app.
//  Combines the phone link (WatchSessionManager) and the HealthKit session (WorkoutManager),
//  decides which screen to show, and turns button taps into commands for the phone.
//

import SwiftUI
import Combine

final class WatchWorkoutViewModel: ObservableObject {

    private let link: WatchSessionManager
    private let workout: WorkoutManager
    private var cancellables = Set<AnyCancellable>()

    init(link: WatchSessionManager = .shared, workout: WorkoutManager = WorkoutManager()) {
        self.link = link
        self.workout = workout

        // Forward changes from the services so the views refresh.
        link.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
        workout.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)

        // The phone opened the app for a workout: start the HealthKit session now, so the app stays alive
        NotificationCenter.default.publisher(for: .phoneStartedWorkout)
            .sink { [weak self] _ in self?.startFromPhone() }
            .store(in: &cancellables)

        // Keep the HealthKit session in step with the phone's session phase.
        link.$snapshot
            .map(\.phase)
            .removeDuplicates()
            .dropFirst()
            .sink { [weak self] phase in self?.syncWorkout(with: phase) }
            .store(in: &cancellables)
    }

    // MARK: - State for the views

    var snapshot: SessionSnapshot { link.snapshot }

    /// Priority: phone far → correction → current session phase.
    var screen: WatchScreen {
        if link.phoneFar { return .phoneFar }
        if let correction = link.correction { return .correction(correction) }
        switch link.snapshot.phase {
        case .ready: return .ready
        case .counting: return .counting
        case .rest: return .rest
        case .paused: return .paused
        case .done: return .done
        case .lesson: return .lesson(playing: link.lessonCue)
        }
    }

    /// The correction screen gets a full red background; everything else is black.
    var background: AnyGradient {
        if case .correction = screen { return WatchTheme.red.gradient }
        return Color.black.gradient
    }

    var heartRate: Int? {
        workout.running && workout.heartRate > 0 ? Int(workout.heartRate) : nil
    }

    // MARK: - Lifecycle

    func onAppear() {
        link.activate()
        workout.requestAuthorization()
        workout.onHeartRate = { [link] bpm in
            link.sendHeartRate(bpm)
        }
        if WatchAppDelegate.isStartRequested { startFromPhone() }
    }

    private func startFromPhone() {
        WatchAppDelegate.isStartRequested = false
        if !workout.running { workout.start() }
    }

    // MARK: - User actions

    func start() { link.send(.start) }
    func pause() { link.send(.pause) }
    func resume() { link.send(.resume) }
    func end() { link.send(.end) }
    func skipRest() { link.send(.skipRest) }
    func finish() { link.send(.finish) }
    func skipExercise() { link.send(.skipExercise) }
    func dismissPhoneFar() { link.dismissPhoneFar() }

    // MARK: - HealthKit session

    /// A running HealthKit workout keeps the app alive (and vibrating) even when the wrist is lowered.
    private func syncWorkout(with phase: SessionPhase) {
        switch phase {
        case .counting, .rest, .paused:
            if !workout.running { workout.start() }
        case .ready, .lesson:
            if workout.running { workout.stop() }
        case .done:
            break
        }
    }
}
