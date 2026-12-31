import Combine
import Foundation

/// Shows the workout on the watch. `TrainingViewModel` is the only brain of the workout:
/// this class copies its state to the watch (screen, vibration, Live Activity) and
/// turns the watch buttons into calls on the same view model.
@MainActor
final class WatchMirror: ObservableObject {
    private let connector = PhoneWatchConnector.shared
    private var lastEvent = -1
    private var lastRestLength = 0
    private var liveActivityExerciseID: String?

    /// Runs while the workout screen is open.
    func run(_ viewModel: TrainingViewModel) async {
        connector.activate()
        connector.onReachabilityChange = { [weak viewModel] isReachable in
            viewModel?.isWatchConnected = isReachable
        }
        connector.onCommand = { [weak self, weak viewModel] command in
            guard let self, let viewModel else { return }
            self.apply(command, to: viewModel)
        }
        viewModel.isWatchConnected = connector.isReachable
        WatchLauncher.launch()

        while !Task.isCancelled {
            if viewModel.eventCount != lastEvent {
                lastEvent = viewModel.eventCount
                publish(viewModel)
            } else if viewModel.rest.total != lastRestLength {
                publish(viewModel, isSilent: true)      // the user asked for a longer rest
            }
            lastRestLength = viewModel.rest.total
            try? await Task.sleep(for: .milliseconds(150))
        }
        stop()
    }

    private func stop() {
        // Back to "ready": the watch ends its workout session and stops using the battery
        connector.send(connector.idleSnapshot())
        connector.onReachabilityChange = nil
        connector.onCommand = nil
        LiveActivityManager.shared.endAll()
        liveActivityExerciseID = nil
    }

    // MARK: - Phone to watch

    private func publish(_ viewModel: TrainingViewModel, isSilent: Bool = false) {
        let snapshot = Self.snapshot(of: viewModel)
        let cue = isSilent ? nil : Self.cue(for: viewModel)
        connector.send(snapshot, cue: cue)
        updateLiveActivity(viewModel, snapshot: snapshot, cue: cue)
    }

    /// One Live Activity for each exercise. Only the end of a set alerts, so it does not nag next to the voice.
    /// It leaves the lock screen when the workout ends.
    private func updateLiveActivity(_ viewModel: TrainingViewModel, snapshot: SessionSnapshot, cue: HapticCue?) {
        if viewModel.state == .summary || viewModel.isEndedEarly {
            LiveActivityManager.shared.endAll()
            liveActivityExerciseID = nil
            return
        }
        guard let state = Self.liveActivityState(of: viewModel, snapshot: snapshot) else { return }
        if liveActivityExerciseID != viewModel.exercise.id {
            liveActivityExerciseID = viewModel.exercise.id
            LiveActivityManager.shared.start(exerciseName: viewModel.exercise.name, state: state)
        }
        LiveActivityManager.shared.update(state, cue: cue == .setDone ? cue : nil)
    }

    /// What the lock screen shows. `nil` keeps what is there: the explanation and the camera guide have nothing to add.
    static func liveActivityState(of viewModel: TrainingViewModel,
                                  snapshot: SessionSnapshot) -> WorkoutActivityAttributes.ContentState? {
        let phase: WorkoutActivityAttributes.ContentState.Phase? = switch viewModel.state {
        case .counting, .counted, .wrong, .unsure, .lostFrame: .counting
        case .paused: .paused
        case .resting: .resting
        default: nil
        }
        guard let phase else { return nil }
        return WorkoutActivityAttributes.ContentState(phase: phase, detail: viewModel.lockScreenDetail,
                                                      reps: snapshot.reps, target: snapshot.repsPerSet,
                                                      restEndsAt: phase == .resting ? snapshot.restEndsAt : nil)
    }

    /// What the watch shows.
    static func snapshot(of viewModel: TrainingViewModel) -> SessionSnapshot {
        var snapshot = SessionSnapshot()
        // After a skip the watch shows the exercise that "start" opens next, not the one that was skipped
        let shown = viewModel.state == .skipped ? (viewModel.nextExercise ?? viewModel.exercise) : viewModel.exercise
        snapshot.exerciseName = shown.name
        snapshot.reps = viewModel.repsDone
        snapshot.repsPerSet = shown.target
        snapshot.set = viewModel.setNumber
        snapshot.totalSets = shown.sets
        snapshot.restDuration = viewModel.rest.total
        snapshot.corrections = viewModel.record.corrections

        // The same numbers as the summary on the phone
        let summary = viewModel.summary
        snapshot.goodReps = summary.correctReps
        snapshot.totalReps = summary.totalReps

        if viewModel.isEndedEarly {
            // The user ended it from the watch or the phone: the watch shows "done" with its button
            snapshot.phase = .done
            return snapshot
        }
        switch viewModel.state {
        case .learning, .positioning, .cameraDenied, .skipped:
            snapshot.phase = .ready
        case .counting, .counted, .wrong, .unsure, .lostFrame:
            snapshot.phase = .counting
        case .paused:
            snapshot.phase = .paused
        case .resting:
            snapshot.phase = .rest
            if !viewModel.isNextSetSameExercise { snapshot.nextExerciseName = viewModel.nextExercise?.name }
            snapshot.restEndsAt = Date().addingTimeInterval(Double(viewModel.rest.secondsLeft))
        case .summary:
            snapshot.phase = .done
        }
        if viewModel.state == .wrong, !viewModel.fix.isEmpty { snapshot.correctionText = viewModel.fix }
        return snapshot
    }

    /// The vibration that goes with the last thing that happened.
    static func cue(for viewModel: TrainingViewModel) -> HapticCue? {
        let previous = viewModel.previousState
        switch viewModel.state {
        case .counted: return viewModel.settings.hapticPerRep ? .good : nil     // corrections always vibrate
        case .wrong:
            if viewModel.fix.isEmpty { return .notCounted }     // no advice: only "not counted"
            let exercise = ExerciseCorrection.exercise(withID: viewModel.exercise.id)
            return exercise.map { ExerciseCorrection.cue(for: $0, fix: viewModel.fix) } ?? .wrongForm
        case .unsure: return .notCounted
        case .lostFrame: return previous == .lostFrame ? nil : .lost     // once, not with every new instruction
        case .counting:
            switch previous {
            case .lostFrame: return .found
            case .positioning: return .start
            case .resting: return .restOver
            default: return nil
            }
        case .resting:
            if previous != .resting { return .setDone }
            return viewModel.rest.secondsLeft == 0 ? .restOver : .restEnding
        case .summary: return .workoutDone
        default: return nil
        }
    }

    // MARK: - Watch to phone

    /// A watch button. Each one does something in every screen it can appear on.
    func apply(_ command: WatchCommand, to viewModel: TrainingViewModel) {
        switch command {
        case .start:
            switch viewModel.state {
            case .learning: viewModel.startPositioning()
            case .positioning: break        // the camera starts the counting when the user stands in the right place
            case .skipped: viewModel.continueAfterSkip()
            case .paused: viewModel.resume()
            default: break
            }
        case .pause:
            if viewModel.isCounting { viewModel.pause() }
        case .resume:
            if viewModel.state == .paused { viewModel.resume() }
        case .end:
            // The watch has no dialog the user can see, so it ends right away, as the phone does after "end".
            // It is the "end" of the paused screen: the user already stopped first.
            guard !viewModel.isEndedEarly else { return }
            if viewModel.hasResults {
                viewModel.endEarly()
            } else {
                viewModel.requestExit(.leave)
            }
        case .skipRest:
            viewModel.startNextSet()    // does nothing outside the rest
        case .skipExercise:
            // Before the exercise, or in the middle of it: the phone then shows the plan to choose from
            let canSkip = viewModel.state == .learning || viewModel.state == .positioning || viewModel.state == .paused
                || viewModel.isCounting
            if canSkip, !viewModel.isEndedEarly { viewModel.skipExercise() }
        case .finish:
            if viewModel.state == .summary {
                viewModel.requestExit(.finish)
            } else if viewModel.isEndedEarly {
                viewModel.requestExit(.leave)
            }
        }
    }
}
