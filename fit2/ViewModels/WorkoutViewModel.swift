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
    var state: WorkoutState

    // Session. Temporary values: they come from the schedule later.
    var exerciseName: String
    var setNumber: Int
    var setsTotal: Int
    var repsDone: Int
    var repsTarget: Int
    var isWatchConnected: Bool
    var plan: WorkoutPlan
    var summary: WorkoutSummary

    // Live texts. Temporary values: they come from the detection engine later.
    var movementName: String
    var liveCue: String
    var mistakeTitle: String
    var mistakeFix: String

    // Rest
    let restDuration = 60
    var restSecondsLeft = 60

    var feeling: Feeling?
    var isEndConfirmPresented = false

    init(state: WorkoutState, exerciseName: String, setNumber: Int, setsTotal: Int,
         repsDone: Int, repsTarget: Int, isWatchConnected: Bool,
         plan: WorkoutPlan, summary: WorkoutSummary,
         movementName: String, liveCue: String, mistakeTitle: String, mistakeFix: String) {
        self.state = state
        self.exerciseName = exerciseName
        self.setNumber = setNumber
        self.setsTotal = setsTotal
        self.repsDone = repsDone
        self.repsTarget = repsTarget
        self.isWatchConnected = isWatchConnected
        self.plan = plan
        self.summary = summary
        self.movementName = movementName
        self.liveCue = liveCue
        self.mistakeTitle = mistakeTitle
        self.mistakeFix = mistakeFix
    }

    // MARK: - Navigation bar

    var screenTitle: String {
        switch state {
        case .resting: "راحة"
        case .skipped: "تمرين اليوم"
        case .summary: ""
        default: "\(exerciseName) · المجموعة \(setNumber.arabic) من \(setsTotal.arabic)"
        }
    }

    var showsCloseButton: Bool { state != .summary }

    // MARK: - Counting texts

    var repsLabel: String {
        "العدّة \(repsDone.arabic) من \(repsTarget.arabic)"
    }

    var remainingText: String {
        let remaining = max(repsTarget - repsDone, 0)
        return remaining == 0 ? "اكتملت المجموعة" : "باقي \(repsText(remaining))"
    }

    var feedback: WorkoutFeedback {
        switch state {
        case .counted:
            WorkoutFeedback(bannerText: "احتُسبت", bannerSymbol: "checkmark", tone: .success,
                            title: repsDone.arabicWord, subtitle: remainingText,
                            message: "نقرة واحدة في الساعة.", canCountManually: false)
        case .wrong:
            WorkoutFeedback(bannerText: mistakeTitle, bannerSymbol: "xmark", tone: .error,
                            title: "أعد العدّة", subtitle: "لم تُحتسب",
                            message: mistakeFix, canCountManually: false)
        case .unsure:
            WorkoutFeedback(bannerText: "لم أرَ الحركة جيدًا", bannerSymbol: "eye", tone: .neutral,
                            title: "لم أحتسبها", subtitle: "ليس لأنها خاطئة",
                            message: nil, canCountManually: true)
        default:
            WorkoutFeedback(bannerText: liveCue, bannerSymbol: "speaker.wave.2.fill", tone: .neutral,
                            title: movementName, subtitle: remainingText,
                            message: "أعدّ معك وأصحّح بالصوت.", canCountManually: false)
        }
    }

    // MARK: - Paused texts

    var pausedDetail: String {
        "\(exerciseName) · المجموعة \(setNumber.arabic) · \(repsDone.arabic) من \(repsTarget.arabic)"
    }

    var setProgress: Double {
        repsTarget > 0 ? min(Double(repsDone) / Double(repsTarget), 1) : 0
    }

    // MARK: - Rest texts

    var restTimeText: String {
        String(format: "%d:%02d", restSecondsLeft / 60, restSecondsLeft % 60)
    }

    var restTimerLabel: String {
        "باقي \(restSecondsLeft.arabic) ثانية من الراحة"
    }

    var restProgress: Double {
        Double(restSecondsLeft) / Double(restDuration)
    }

    var restFinishedText: String {
        "انتهت المجموعة \(setNumber.arabic) · \(repsDone.arabic) من \(repsTarget.arabic) صحيحة"
    }

    var nextSetText: String {
        "المجموعة \((setNumber + 1).arabic) من \(setsTotal.arabic) · \(repsText(repsTarget))"
    }

    // MARK: - End confirmation texts

    var endConfirmMessage: String {
        let saved = "سأحفظ ما أنجزته، وتتابع الباقي لاحقًا من «تمريني»."
        let setsDone = setNumber - 1
        switch setsDone {
        case ...0: return saved
        case 1: return "أنهيت مجموعة واحدة. " + saved
        case 2: return "أنهيت مجموعتين. " + saved
        default: return "أنهيت \(setsDone.arabic) مجموعات. " + saved
        }
    }

    var skipOnlyTitle: String { "تخطَّ \(exerciseName) فقط" }

    // MARK: - Skipped texts

    var continueTitle: String {
        plan.nextExerciseName.map { "تابع: \($0)" } ?? "تابع"
    }

    // MARK: - Summary texts

    var summaryHeadline: String { "أنهيت تمرين اليوم · \(summary.workoutName)" }

    var summaryTitle: String { "\(summary.accuracy.arabic)% عدّات صحيحة" }

    var summaryDetail: String {
        "\(summary.correctReps.arabic) من \(summary.totalReps.arabic)، والتصحيحات \(summary.corrections.arabic)"
    }

    // MARK: - Actions

    func pause() { state = .paused }

    func resume() { state = .counting }

    /// VoiceOver two-finger double tap. Works only while exercising.
    func togglePause() {
        switch state {
        case .paused: resume()
        case .counting, .counted, .wrong, .unsure: pause()
        default: break
        }
    }

    func restartSet() {
        repsDone = 0
        state = .counting
    }

    func countManually() {
        repsDone = min(repsDone + 1, repsTarget)
        if repsDone == repsTarget {
            finishSet()
        } else {
            state = .counted
        }
    }

    /// The detection engine calls this when the set is complete.
    func finishSet() {
        if setNumber < setsTotal {
            restSecondsLeft = restDuration
            state = .resting
        } else {
            state = .summary   // TODO: move to the next exercise when the plan has one.
        }
    }

    func startNextSet() {
        guard state == .resting else { return }
        setNumber += 1
        repsDone = 0
        state = .counting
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
        state = .skipped
    }

    func returnToSkipped() { state = .counting }

    func continueAfterSkip() {
        // TODO: load the next exercise from the plan.
        state = .counting
    }

    // MARK: - Helpers

    /// "عدّة واحدة", "عدّتان", "5 عدّات", "12 عدّة".
    private func repsText(_ count: Int) -> String {
        switch count {
        case 1: "عدّة واحدة"
        case 2: "عدّتان"
        case 3...10: "\(count.arabic) عدّات"
        default: "\(count.arabic) عدّة"
        }
    }
}
