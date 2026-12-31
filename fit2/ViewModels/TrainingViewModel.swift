import Foundation
import Observation

/// One workout: explanation > position > counting > rest, then the next exercise.
@Observable
final class TrainingViewModel {
    private(set) var state: WorkoutState
    private(set) var previousState: WorkoutState
    private(set) var eventCount = 0         // grows with every rep and instruction, see `show`

    let plan: TrainingPlan
    private(set) var record: WorkoutProgress
    private(set) var rest = RestTimer()
    private var clock: WorkoutClock
    private(set) var isRepeating = false    // the last rep was wrong
    private(set) var isEndedEarly = false   // the user left, and sees what is saved
    private let knownExerciseIDs: Set<String>
    let settings: AccessibilitySettings     // the user's choices in the accessibility settings
    var isEndConfirmPresented = false

    /// The workout asks its screen to close: the watch's "done" and "end" buttons use it.
    enum Exit { case finish, leave }
    var exitRequest: Exit?

    // Live texts. The camera sends them.
    private(set) var instruction = CoachText.intro
    private(set) var fix = ""

    // Devices and voice
    var isWatchConnected = false
    var isVoiceAvailable = false
    var isMuted: Bool               // starts from the settings, then the mute button changes it
    var isVoiceOverOn = false       // follows the phone, see `announcement`

    /// Called whenever there is something new to save.
    var onChange: () -> Void = {}

    /// Called when the camera should guide the user from the beginning.
    /// A workout that opens in `.positioning` does not call it: the camera guides as soon as it appears.
    var onGuideStart: () -> Void = {}
    var onGuideRestart: () -> Void = {}     // the camera says the explanation again
    var isExplaining = false                // the recorded explanation is playing
    var onSkipExplanation: () -> Void = {}

    /// Starts from `progress`: a new workout, or one the user left earlier.
    /// The exercises in `knownExerciseIDs` go straight to the camera, without their explanation.
    init(plan: TrainingPlan = .fullBody, progress: WorkoutProgress = WorkoutProgress(),
         knownExerciseIDs: Set<String> = [], state: WorkoutState? = nil, settings: AccessibilitySettings = .load()) {
        var record = progress
        record.exerciseIndex = min(progress.exerciseIndex, plan.exercises.count - 1)

        self.plan = plan
        self.record = record
        self.knownExerciseIDs = knownExerciseIDs
        self.settings = settings
        isMuted = !settings.voiceGuidance
        clock = WorkoutClock(seconds: progress.seconds)
        let isKnown = knownExerciseIDs.contains(plan.exercises[record.exerciseIndex].id)
        let first = state ?? Self.openingState(for: record, isKnown: isKnown)
        self.state = first
        previousState = first
    }

    // MARK: - Current exercise

    var exercises: [TrainingExercise] { plan.exercises }
    var exercise: TrainingExercise { exercises[record.exerciseIndex] }
    var setNumber: Int { record.setNumber }
    var setsTotal: Int { exercise.sets }
    var repsDone: Int { record.repsDone }
    var repsTarget: Int { exercise.target }

    /// The exercise after this one that is not skipped and not done yet.
    var nextExercise: TrainingExercise? { record.nextPendingIndex(in: exercises).map { exercises[$0] } }

    var isNextSetSameExercise: Bool { setNumber < setsTotal }

    /// The next exercise is new to the user, so it opens on its explanation.
    var isNextExerciseNew: Bool { nextExercise.map { !knownExerciseIDs.contains($0.id) } ?? false }

    // MARK: - Saving

    /// What to save right now.
    var progress: WorkoutProgress {
        var progress = record
        progress.seconds = clock.seconds
        progress.isFinished = state == .summary
        if state == .resting {
            progress.moveToNextSet(of: exercise, in: exercises)        // this set is done
        } else if state == .skipped {
            progress.skippedIDs.removeAll { $0 == exercise.id }     // not decided yet
        }
        return progress
    }

    /// `false` when there is nothing to save, so the workout closes without a question.
    var hasProgress: Bool { progress.hasStarted }

    /// The results until now. A set the user stopped in the middle counts too.
    var summary: WorkoutSummary {
        var progress = progress
        if progress.exerciseIndex < exercises.count, !progress.isFinished {
            progress.saveSet(of: exercises[progress.exerciseIndex])
        }
        return WorkoutSummary(plan: plan, progress: progress)
    }

    /// Something was counted, so there is a result to show. The first try in the onboarding has its own ending.
    var hasResults: Bool { plan != .trial && summary.totalReps > 0 }

    /// The user skipped every exercise, so the workout closes without a summary.
    var isFinishedWithoutReps: Bool { state == .summary && summary.totalReps == 0 }

    // MARK: - What the camera and the screen need to know

    /// Reps count only here. Not while the "end workout?" question is open.
    var isCounting: Bool { state.isInSet && !isEndConfirmPresented }

    /// The camera looks and the coach speaks only in these states.
    var isWatching: Bool { state.needsCamera && !isEndConfirmPresented }

    var isCoachMuted: Bool { isMuted || !isWatching }

    /// The phone stands far from the user, so its screen must not lock.
    var keepsScreenOn: Bool { state.needsCamera || state == .resting }

    // MARK: - From the camera
    // The detection code calls only these seven functions.

    /// What the user should do to stand in the right place: "ابتعد خطوة إلى الخلف."
    func guidePosition(_ text: String) {
        guard state == .positioning else { return }
        instruction = text
        show(.positioning)
    }

    /// The position is right, so the counting starts on its own.
    func positionReady() {
        if state == .positioning { show(.counting) }
    }

    /// One correct rep.
    func countRep() {
        guard isCounting, repsDone < repsTarget else { return }
        record.countRep(isFirstTry: !isRepeating)
        isRepeating = false
        // The last rep is also shown as "counted" first. The rest starts after a moment (see `clearFeedback`),
        // so the number is heard and seen before the screen changes.
        show(.counted)
    }

    /// An incomplete rep. It is not counted, and the user repeats it.
    func rejectRep(fix: String) {
        guard isCounting, !isSetComplete else { return }
        self.fix = fix
        record.corrections += 1
        isRepeating = true
        show(.wrong)
    }

    /// The camera did not see the rep well enough to judge it.
    func flagUnsureRep() {
        if isCounting, !isSetComplete { show(.unsure) }
    }

    /// The body left the picture. Call it again when the instruction changes.
    func loseBody(_ text: String = CoachText.bodyNotVisible) {
        guard (isCounting && !isSetComplete) || state == .lostFrame else { return }
        instruction = text
        show(.lostFrame)
    }

    func findBody() {
        if state == .lostFrame { show(.counting) }
    }

    /// The screen checks this on its own, so the detection code does not need to.
    func cameraAccessChanged(isDenied: Bool) {
        if isDenied && state.needsCamera {
            show(.cameraDenied)
        } else if !isDenied && state == .cameraDenied {
            startPositioning()
        }
    }

    // MARK: - Position and pause

    /// "Got it": from the explanation to the camera.
    func startPositioning() {
        instruction = CoachText.intro
        show(.positioning)
        onGuideStart()
    }

    /// "Restart the guide": the sentence and the voice begin again, and the camera guides from the start.
    func restartGuide() {
        instruction = CoachText.intro
        show(.positioning)
        onGuideRestart()
    }

    /// "Skip explanation": the voice stops and the position guide starts at once.
    func skipExplanation() {
        isExplaining = false
        onSkipExplanation()
    }

    func pause() {
        show(.paused)
        onChange()
    }

    func resume() {
        guard !isEndedEarly else { return }
        if isSetComplete { finishSet() } else { show(.counting) }
    }

    /// A call came in, or the user went to another app.
    func appWentToBackground() {
        if state.isInSet || state == .lostFrame { pause() }
    }

    /// VoiceOver's two-finger double tap. Works only while exercising.
    func togglePause() {
        if state == .paused {
            resume()
        } else if isCounting {
            pause()
        }
    }

    /// Shows "counted" for a moment, then goes back to the normal screen.
    /// After the last rep of a set it goes on to the rest instead.
    func clearFeedback() async {
        guard state == .counted else { return }
        try? await Task.sleep(for: .seconds(1.5))
        if !Task.isCancelled, state == .counted { completeFeedback() }
    }

    /// Ends the "counted" moment now: the next rep, or the rest after the last one.
    func completeFeedback() {
        guard state == .counted else { return }
        if isSetComplete { finishSet() } else { show(.counting) }
    }

    /// All the reps of the set are counted.
    private var isSetComplete: Bool { repsDone >= repsTarget }

    // MARK: - Sets and rest

    /// Repeats the same set, also from the rest screen after finishing it.
    func restartSet() {
        if state == .resting { record.sets.removeLast() }
        startSet(setNumber)
    }

    /// The next set of the same exercise, or the next exercise.
    func startNextSet() {
        guard state == .resting else { return }
        if isNextSetSameExercise {
            startSet(setNumber + 1)
        } else {
            openNextExercise()
        }
    }

    func extendRest() { rest.extend() }

    /// Counts the rest down, then moves on.
    func runRestTimer() async {
        while rest.secondsLeft > 0 {
            try? await Task.sleep(for: .seconds(1))
            if Task.isCancelled { return }
            let before = rest.secondsLeft
            rest.update()
            if before > 10, (1...10).contains(rest.secondsLeft) { show(.resting) }      // announces it
        }
        if rest.isOverdue() && isNextSetSameExercise {
            show(.resting)          // the user just came back, so they start when ready
        } else {
            startNextSet()
        }
    }

    // MARK: - Skip and end

    func close() {
        if !isEndedEarly { isEndConfirmPresented = true }
    }

    func requestExit(_ exit: Exit) { exitRequest = exit }

    func dismissEndConfirm() { isEndConfirmPresented = false }

    /// Stops the camera and the counting, saves, and shows what the user did.
    func endEarly() {
        // In the rest the set is already saved: move past it, or the summary counts it twice
        if state == .resting { record.moveToNextSet(of: exercise, in: exercises) }
        isEndConfirmPresented = false
        isEndedEarly = true
        pause()
    }

    func skipExercise() {
        isEndConfirmPresented = false
        if state == .resting {
            // After the last set nothing is left to skip, so the next exercise opens
            guard isNextSetSameExercise else { return startNextSet() }
            record.moveToNextSet(of: exercise, in: exercises)
        }
        record.skippedIDs.append(exercise.id)
        show(.skipped)
    }

    func returnToSkipped() {
        let id = exercise.id        // read before the change: both live in `record`
        record.skippedIDs.removeAll { $0 == id }
        if Self.openingState(for: record, isKnown: knownExerciseIDs.contains(id)) == .learning {
            show(.learning)
        } else {
            startPositioning()
        }
    }

    /// After skipping: the user picks any exercise of the plan that is not done, before or after this one.
    /// Going forward, the ones in between stay skipped, so the user can come back to them.
    func chooseExercise(id: String) {
        guard state == .skipped, let target = exercises.firstIndex(where: { $0.id == id }),
              target != record.exerciseIndex, !record.isCompleted(exercises[target]) else { return }
        record.saveSet(of: exercise)
        if target > record.exerciseIndex {
            for item in exercises[(record.exerciseIndex + 1)..<target]
            where !record.skippedIDs.contains(item.id) && !record.isCompleted(item) {
                record.skippedIDs.append(item.id)
            }
        }
        record.skippedIDs.removeAll { $0 == id }
        let isNew = !knownExerciseIDs.contains(id)
        record.startSet(1, exerciseIndex: target)
        isRepeating = false
        if isNew { show(.learning) } else { startPositioning() }
        onChange()
    }

    func continueAfterSkip() {
        record.saveSet(of: exercise)
        if nextExercise == nil {
            show(.summary)
        } else {
            openNextExercise()
        }
        onChange()
    }

    // MARK: - Helpers

    /// The only way to change the state. `eventCount` grows even when the state stays the same,
    /// so two reps in a row are both announced.
    private func show(_ newState: WorkoutState) {
        if state == .resting && newState != .resting { clock.add(rest.elapsed) }
        if newState.isInSet { clock.start() } else { clock.stop() }
        previousState = state
        state = newState
        eventCount += 1
    }

    /// A new exercise opens on its explanation. One the user knows or already started opens on the camera.
    private static func openingState(for record: WorkoutProgress, isKnown: Bool) -> WorkoutState {
        !isKnown && record.setNumber == 1 && record.repsDone == 0 ? .learning : .positioning
    }

    private func startSet(_ number: Int) {
        record.startSet(number, exerciseIndex: record.exerciseIndex)
        isRepeating = false
        show(.counting)
    }

    private func openNextExercise() {
        let isNew = isNextExerciseNew
        record.startSet(1, exerciseIndex: record.nextPendingIndex(in: exercises) ?? record.exerciseIndex + 1)
        isRepeating = false
        if isNew { show(.learning) } else { startPositioning() }
    }

    private func finishSet() {
        record.saveSet(of: exercise)
        if !isNextSetSameExercise && nextExercise == nil {
            show(.summary)
        } else {
            rest = RestTimer()
            show(.resting)
        }
        onChange()
    }
}
