import Foundation

// Everything the workout screens show or say. No logic here: it only reads the state.
extension WorkoutViewModel {
    // MARK: - Navigation bar

    var screenTitle: String {
        switch state {
        case .resting: "راحة"
        case .skipped: "تمرين اليوم"
        case .summary: ""
        default: positionText
        }
    }

    var showsCloseButton: Bool { state != .summary }

    // MARK: - Counting texts

    var repsLabel: String {
        let unit = exercise.unit == .reps ? "العدّة" : "الثانية"
        return "\(unit) \(repsDone.arabic) من \(repsTarget.arabic)"
    }

    var remainingText: String {
        let remaining = max(repsTarget - repsDone, 0)
        return remaining == 0 ? "اكتملت المجموعة" : "باقي \(amountText(remaining))"
    }

    var feedback: WorkoutFeedback {
        switch state {
        case .counted:
            WorkoutFeedback(bannerText: "احتُسبت", bannerSymbol: "checkmark", tone: .success,
                            title: repsDone.arabicWord, subtitle: remainingText,
                            message: isWatchConnected ? "نقرة واحدة في الساعة." : nil, canCountManually: false)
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

    /// "سكوات · المجموعة 2 من 3"
    var positionText: String { plan.positionText(exerciseIndex: exerciseIndex, setNumber: setNumber) }

    var pausedDetail: String {
        "\(exercise.name) · المجموعة \(setNumber.arabic) · \(repsDone.arabic) من \(repsTarget.arabic)"
    }

    var setProgress: Double {
        repsTarget > 0 ? min(Double(repsDone) / Double(repsTarget), 1) : 0
    }

    // MARK: - Rest texts

    var restTimeText: String {
        String(format: "%d:%02d", restSecondsLeft / 60, restSecondsLeft % 60)
    }

    var restTimerLabel: String { "باقي \(restSecondsLeft.arabic) ثانية من الراحة" }

    var restProgress: Double { Double(restSecondsLeft) / Double(restDuration) }

    var restFinishedText: String {
        "انتهت المجموعة \(setNumber.arabic) · \((sets.last?.correct ?? 0).arabic) من \(repsTarget.arabic) صحيحة"
    }

    var nextSetText: String {
        if setNumber < setsTotal {
            return "المجموعة \((setNumber + 1).arabic) من \(setsTotal.arabic) · \(amountText(repsTarget))"
        }
        return nextExercise.map { "\($0.name) · \($0.detail)" } ?? ""
    }

    /// Says exactly what comes next: "ابدأ المجموعة 3" or "ابدأ: بلانك".
    var nextButtonTitle: String {
        if setNumber < setsTotal { return "ابدأ المجموعة \((setNumber + 1).arabic)" }
        return "ابدأ: \(nextExercise?.name ?? "")"
    }

    // MARK: - End confirmation texts

    var endConfirmMessage: String {
        let saved = "سأحفظ ما أنجزته، وتتابع الباقي لاحقًا من «تمريني»."
        switch setNumber - 1 {
        case ...0: return saved
        case 1: return "أنهيت مجموعة من \(exercise.name). " + saved
        default: return "أنهيت مجموعتين من \(exercise.name). " + saved
        }
    }

    var skipOnlyTitle: String { "تخطَّ \(exercise.name) فقط" }

    var continueTitle: String {
        nextExercise.map { "تابع: \($0.name)" } ?? "أنهِ التمرين"
    }

    // MARK: - Summary

    var summaryHeadline: String { "أنهيت تمرين اليوم · \(summary.workoutName)" }

    var summaryTitle: String {
        summary.totalReps > 0 ? "\(summary.accuracy.arabic)% عدّات صحيحة" : "انتهى التمرين"
    }

    var summaryDetail: String {
        "\(summary.correctReps.arabic) من \(summary.totalReps.arabic)، والتصحيحات \(summary.corrections.arabic)"
    }

    // MARK: - VoiceOver

    /// What to say when the screen changes on its own. `nil` means stay quiet.
    func announcement(from old: WorkoutState) -> String? {
        switch state {
        case .counting:
            // Quiet between reps. Speaks only when counting starts again.
            [.paused, .resting, .skipped, .lostFrame].contains(old) ? "نعدّ الآن. \(positionText)" : nil
        case .counted: repsDone.arabicWord
        case .wrong: "لم تُحتسب. \(mistakeTitle). \(mistakeFix)"
        case .unsure: "لم أرَ الحركة جيدًا، فلم أحتسبها"
        case .lostFrame: "لا أراك كاملًا. توقّف العدّ. تراجع ببطء"
        case .paused: "توقّف التمرين مؤقتًا"
        case .resting: "\(restFinishedText). راحة \(restDuration.arabic) ثانية"
        case .skipped: "تخطّيت \(exercise.name)"
        case .summary: "\(summaryHeadline). \(summaryTitle)"
        }
    }

    // MARK: - Helpers

    /// "عدّة واحدة", "عدّتان", "5 عدّات", "12 عدّة", "30 ثانية".
    private func amountText(_ count: Int) -> String {
        let isReps = exercise.unit == .reps
        switch count {
        case 1: return isReps ? "عدّة واحدة" : "ثانية واحدة"
        case 2: return isReps ? "عدّتان" : "ثانيتان"
        case 3...10: return "\(count.arabic) \(isReps ? "عدّات" : "ثوانٍ")"
        default: return "\(count.arabic) \(isReps ? "عدّة" : "ثانية")"
        }
    }
}
