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
        connector.send(SessionSnapshot())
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
        snapshot.exerciseName = viewModel.exercise.name
        snapshot.reps = viewModel.repsDone
        snapshot.repsPerSet = viewModel.repsTarget
        snapshot.set = viewModel.setNumber
        snapshot.totalSets = viewModel.setsTotal
        snapshot.restDuration = viewModel.rest.total
        snapshot.corrections = viewModel.record.corrections

        let savedReps = viewModel.record.sets.reduce(0) { $0 + $1.counted }
        switch viewModel.state {
        case .learning, .positioning, .cameraDenied, .skipped:
            snapshot.phase = .ready
        case .counting, .counted, .wrong, .unsure, .lostFrame:
            snapshot.phase = .counting
            snapshot.goodReps = savedReps + viewModel.repsDone
        case .paused:
            snapshot.phase = .paused
            snapshot.goodReps = savedReps + viewModel.repsDone
        case .resting:
            snapshot.phase = .rest
            snapshot.goodReps = savedReps
            snapshot.restEndsAt = Date().addingTimeInterval(Double(viewModel.rest.secondsLeft))
        case .summary:
            snapshot.phase = .done
            snapshot.goodReps = savedReps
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
            return exercise.map(ExerciseCorrection.cue(for:)) ?? .wrongForm
        case .unsure: return .notCounted
        case .lostFrame: return .lost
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

    private func apply(_ command: WatchCommand, to viewModel: TrainingViewModel) {
        switch command {
        case .start:
            if viewModel.state == .learning { viewModel.startPositioning() }
            if viewModel.state == .paused { viewModel.resume() }
        case .pause:
            if viewModel.isCounting { viewModel.pause() }
        case .resume:
            if viewModel.state == .paused { viewModel.resume() }
        case .end:
            viewModel.close()           // the phone asks "end the workout?" first
        case .skipRest:
            viewModel.startNextSet()    // does nothing outside the rest
        case .finish:
            break
        }
    }
}
