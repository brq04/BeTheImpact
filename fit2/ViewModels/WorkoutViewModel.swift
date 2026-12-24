import Foundation
import Observation

enum WorkoutState: CaseIterable {
    case counting
    case counted
    case wrong
    case unsure
    case lostFrame
    case paused
    case resting
    case skipped
    case summary
}

enum FeedbackTone {
    case neutral
    case success
    case error
}

/// Everything the banner and the bottom sheet need for one state.
struct WorkoutFeedback {
    let bannerText: String
    let bannerSymbol: String
    let tone: FeedbackTone
    let title: String
    let subtitle: String
    let message: String?
    let canCountManually: Bool
}

@Observable
final class WorkoutViewModel {
    private(set) var state: WorkoutState

    // Session
    let plan: TrainingPlan
    let exercises: [Exercise]
    private(set) var exerciseIndex: Int
    private(set) var setNumber: Int
    private(set) var repsDone: Int
    var isWatchConnected = false

    // Live texts. The detection engine sends them.
    private(set) var movementName = "نزول"
    private(set) var liveCue = "انزل قليلًا، باقي 4 درجات"
    private(set) var mistakeTitle = "ركبتاك مائلتان للداخل"
    private(set) var mistakeFix = "اجعل ركبتيك على خط أصابع قدميك."

    // Rest
    let restDuration = 60
    private(set) var restSecondsLeft = 60

    var isEndConfirmPresented = false

    // Results
    private(set) var sets: [SetResult]
    private var skippedIDs: [String]
    private var correctInSet: Int
    private var corrections: Int
    private(set) var isRepeating = false

    // Training time. It stops while the workout is paused.
    private var savedSeconds: Int
    private var runningSince: Date?

    /// Called whenever there is something new to save.
    var onChange: () -> Void = {}

    var feeling: Feeling? {
        didSet { onChange() }
    }

    /// Starts from `progress`: a new workout, or one the user left earlier.
    init(plan: TrainingPlan = .fullBody, progress: WorkoutProgress = WorkoutProgress(),
         state: WorkoutState = .counting) {
        self.plan = plan
        exercises = plan.exercises
        self.state = state
        exerciseIndex = min(progress.exerciseIndex, plan.exercises.count - 1)
        setNumber = progress.setNumber
        repsDone = progress.repsDone
        correctInSet = progress.correctInSet
        sets = progress.sets
        skippedIDs = progress.skippedIDs
        corrections = progress.corrections
        savedSeconds = progress.seconds
        feeling = progress.feeling
        runningSince = .now
    }

    // MARK: - Progress

    /// What to save right now.
    var progress: WorkoutProgress {
        var progress = WorkoutProgress(exerciseIndex: exerciseIndex, setNumber: setNumber,
                                       repsDone: repsDone, correctInSet: correctInSet,
                                       sets: sets, skippedIDs: skippedIDs, corrections: corrections,
                                       seconds: seconds, feeling: feeling, isFinished: state == .summary)
        if state == .resting {
            // This set is done, so the user continues from the next one.
            progress.exerciseIndex = setNumber < setsTotal ? exerciseIndex : exerciseIndex + 1
            progress.setNumber = setNumber < setsTotal ? setNumber + 1 : 1
            progress.repsDone = 0
            progress.correctInSet = 0
        } else if state == .skipped {
            // Not decided yet, so the user comes back to this exercise.
            progress.skippedIDs.removeAll { $0 == exercise.id }
        }
        return progress
    }

    var summary: WorkoutSummary { WorkoutSummary(plan: plan, progress: progress) }

    private var seconds: Int {
        savedSeconds + Int(runningSince.map { Date.now.timeIntervalSince($0) } ?? 0)
    }

    private func stopClock() {
        savedSeconds = seconds
        runningSince = nil
    }

    // MARK: - Current exercise

    var exercise: Exercise { exercises[exerciseIndex] }
    var setsTotal: Int { exercise.sets }
    var repsTarget: Int { exercise.target }

    var nextExercise: Exercise? {
        exerciseIndex + 1 < exercises.count ? exercises[exerciseIndex + 1] : nil
    }

    // MARK: - Plan

    var todayPlan: TodayPlan {
        TodayPlan(plan: plan, exercises: exercises.enumerated().map { index, item in
            let isCurrent = index == exerciseIndex
            let status: PlanExercise.Status = if skippedIDs.contains(item.id) {
                .skipped
            } else if index < exerciseIndex {
                .done
            } else if index == exerciseIndex + 1 {
                .next
            } else {
                .upcoming
            }
            let detail = isCurrent && setNumber > 1
                ? "أنهيت مجموعة \((setNumber - 1).arabic) من \(item.sets.arabic)"
                : item.detail
            return PlanExercise(id: item.id, name: item.name, detail: detail, status: status,
                                canReturn: isCurrent && status == .skipped)
        })
    }

    // MARK: - From the detection engine
    // The camera code calls only these six functions.

    /// The user is moving. `cue` is what to do right now.
    func showCue(_ cue: String, movement: String) {
        guard isCounting else { return }
        liveCue = cue
        movementName = movement
        state = .counting
    }

    /// One correct rep, or one correct second.
    func countRep() {
        guard isCounting, repsDone < repsTarget else { return }
        repsDone += 1
        if !isRepeating { correctInSet += 1 }
        isRepeating = false

        if repsDone == repsTarget {
            finishSet()
        } else {
            state = exercise.unit == .reps ? .counted : .counting
        }
    }

    /// A wrong rep. It is not counted, and the user repeats it.
    func rejectRep(mistake: String, fix: String) {
        guard isCounting else { return }
        mistakeTitle = mistake
        mistakeFix = fix
        corrections += 1
        isRepeating = true
        state = .wrong
    }

    /// The camera did not see the rep well enough to judge it.
    func flagUnsureRep() {
        if isCounting { state = .unsure }
    }

    func loseBody() {
        if isCounting { state = .lostFrame }
    }

    func findBody() {
        if state == .lostFrame { state = .counting }
    }

    // MARK: - Actions

    /// Reps count only here. Not while the "end workout?" question is open.
    var isCounting: Bool {
        switch state {
        case .counting, .counted, .wrong, .unsure: !isEndConfirmPresented
        default: false
        }
    }

    func pause() {
        stopClock()
        state = .paused
        onChange()
    }

    func resume() {
        if runningSince == nil { runningSince = .now }
        state = .counting
    }

    /// A call came in, or the user went to another app.
    func appWentToBackground() {
        if isCounting || state == .lostFrame { pause() }
    }

    /// VoiceOver two-finger double tap. Works only while exercising.
    func togglePause() {
        if state == .paused {
            resume()
        } else if isCounting {
            pause()
        }
    }

    /// Repeats the same set, also from the rest screen after finishing it.
    func restartSet() {
        if state == .resting { sets.removeLast() }
        beginSet()
    }

    func startNextSet() {
        guard state == .resting else { return }
        if setNumber < setsTotal {
            setNumber += 1
        } else {
            exerciseIndex += 1
            setNumber = 1
        }
        beginSet()
    }

    /// Counts the rest down, then starts the next set.
    @MainActor
    func runRestTimer() async {
        while restSecondsLeft > 0 {
            try? await Task.sleep(for: .seconds(1))
            if Task.isCancelled { return }
            restSecondsLeft -= 1
        }
        startNextSet()
    }

    func close() { isEndConfirmPresented = true }

    func dismissEndConfirm() { isEndConfirmPresented = false }

    func skipExercise() {
        isEndConfirmPresented = false
        skippedIDs.append(exercise.id)
        state = .skipped
    }

    func returnToSkipped() {
        skippedIDs.removeAll { $0 == exercise.id }
        state = .counting
    }

    func continueAfterSkip() {
        saveSet()
        guard nextExercise != nil else {
            finishWorkout()
            return
        }
        exerciseIndex += 1
        setNumber = 1
        beginSet()
        onChange()
    }

    // MARK: - Helpers

    private func beginSet() {
        repsDone = 0
        correctInSet = 0
        isRepeating = false
        resume()
    }

    private func finishSet() {
        saveSet()
        if setNumber == setsTotal && nextExercise == nil {
            finishWorkout()
        } else {
            restSecondsLeft = restDuration
            state = .resting
            onChange()
        }
    }

    private func finishWorkout() {
        stopClock()
        state = .summary
        onChange()
    }

    private func saveSet() {
        guard repsDone > 0 else { return }
        sets.append(SetResult(exerciseID: exercise.id, setNumber: setNumber, counted: repsDone, correct: correctInSet))
    }
}
