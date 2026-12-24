import Foundation

// Everything the workout screens show or say. No logic here: it only reads the state.
extension TrainingViewModel {
    // MARK: - Navigation bar

    var screenTitle: String {
        switch state {
        case .learning: exercise.name
        case .resting: "راحة"
        case .skipped: "تمرين اليوم"
        case .summary: ""
        default: positionText
        }
    }

    var showsCloseButton: Bool { state != .summary }

    var closeTitle: String { hasProgress ? "إنهاء التمرين" : "إغلاق" }

    var showsMuteButton: Bool { isVoiceAvailable && isWatching }

    var muteTitle: String { isMuted ? "شغّل صوت المدرب" : "اكتم صوت المدرب" }

    // MARK: - Camera guide texts

    var isLost: Bool { state == .lostFrame }

    var guideNote: String {
        isLost ? "يكمل العدّ وحده حين أراك." : "يبدأ العدّ وحده حين يصبح وضعك صحيحًا."
    }

    // MARK: - Counting texts

    var repsLabel: String { "العدّة \(repsDone.arabic) من \(repsTarget.arabic)" }

    var remainingText: String {
        let remaining = max(repsTarget - repsDone, 0)
        return remaining == 0 ? "اكتملت المجموعة" : "باقي \(remaining.counted(.rep))"
    }

    var feedback: WorkoutFeedback {
        switch state {
        case .counted:
            WorkoutFeedback(bannerText: "احتُسبت", bannerSymbol: "checkmark", tone: .success,
                            title: repsDone.arabicWord, subtitle: remainingText,
                            message: isWatchConnected ? "نقرة واحدة في الساعة." : nil)
        case .wrong:
            WorkoutFeedback(bannerText: fix, bannerSymbol: "xmark", tone: .error,
                            title: "أعد العدّة", subtitle: "الحركة لم تكتمل، فلم تُحتسب",
                            message: exercise.reminder)
        case .unsure:
            WorkoutFeedback(bannerText: "لم أرَ الحركة جيدًا", bannerSymbol: "eye", tone: .neutral,
                            title: "لم أحتسبها", subtitle: "ليس لأنها خاطئة",
                            message: nil, canCountManually: true)
        default:
            WorkoutFeedback(bannerText: repsDone == 0 ? CoachText.ready : "أعدّ معك",
                            bannerSymbol: "figure.strengthtraining.functional", tone: .neutral,
                            title: remainingText, subtitle: exercise.reminder, message: nil)
        }
    }

    // MARK: - Plan, shown after skipping an exercise

    var todayPlan: TodayPlan {
        TodayPlan(plan: plan, exercises: exercises.enumerated().map { index, item in
            let isCurrent = index == record.exerciseIndex
            let status = status(of: item, at: index)
            let detail = isCurrent && setNumber > 1
                ? "\(finishedSetsText) من \(item.sets.arabic)"
                : item.detail
            return PlanExercise(id: item.id, name: item.name, detail: detail, status: status,
                                canReturn: isCurrent && status == .skipped)
        })
    }

    private func status(of item: TrainingExercise, at index: Int) -> PlanExercise.Status {
        if record.skippedIDs.contains(item.id) { return .skipped }
        if index < record.exerciseIndex { return .done }
        return index == record.exerciseIndex + 1 ? .next : .upcoming
    }

    // MARK: - Paused texts

    /// "سكوات · المجموعة 2 من 3"
    var positionText: String { plan.positionText(exerciseIndex: record.exerciseIndex, setNumber: setNumber) }

    var pausedDetail: String {
        "\(exercise.name) · المجموعة \(setNumber.arabic) · \(repsDone.arabic) من \(repsTarget.arabic)"
    }

    var setProgress: Double {
        repsTarget > 0 ? min(Double(repsDone) / Double(repsTarget), 1) : 0
    }

    // MARK: - Rest texts

    var restTimeText: String {
        String(format: "%d:%02d", rest.secondsLeft / 60, rest.secondsLeft % 60)
    }

    var restTimerLabel: String { "باقي \(rest.secondsLeft.counted(.second)) من الراحة" }

    var restFinishedText: String {
        "انتهت المجموعة \(setNumber.arabic) · \((record.sets.last?.correct ?? 0).arabic) من \(repsTarget.arabic) صحيحة"
    }

    var nextSetText: String {
        if isNextSetSameExercise {
            return "المجموعة \((setNumber + 1).arabic) من \(setsTotal.arabic) · \(repsTarget.counted(.rep))"
        }
        return nextExercise.map { "\($0.name) · \($0.detail)" } ?? ""
    }

    /// Says exactly what comes next: "ابدأ المجموعة 3" or "التالي: شرح لانجز".
    var nextButtonTitle: String {
        isNextSetSameExercise ? "ابدأ المجموعة \((setNumber + 1).arabic)" : "التالي: شرح \(nextExercise?.name ?? "")"
    }

    // MARK: - End confirmation texts

    var endConfirmMessage: String {
        let saved = "سأحفظ ما أنجزته، وتتابع الباقي لاحقًا من «تمريني»."
        return setNumber == 1 ? saved : "\(finishedSetsText) من \(exercise.name). \(saved)"
    }

    private var finishedSetsText: String {
        setNumber == 2 ? "أنهيت مجموعة" : "أنهيت مجموعتين"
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

    /// What VoiceOver says now. `nil` means stay quiet, so it never talks over the voice coach.
    var announcement: String? {
        if isVoiceAvailable && !isMuted && isSaidByCoach { return nil }
        return switch state {
        case .learning: "شرح \(exercise.name). ابدأ حين تستعد"
        case .positioning: instruction
        case .counting: countingAnnouncement
        case .counted: repsDone.arabicWord
        case .wrong: "لم تُحتسب. \(fix)"
        case .unsure: "لم أرَ الحركة جيدًا، فلم أحتسبها"
        case .lostFrame: "توقّف العدّ. \(instruction)"
        case .paused: "توقّف التمرين مؤقتًا"
        case .cameraDenied: "الكاميرا غير مفعّلة. فعّلها من الإعدادات لأعدّ معك"
        case .resting where rest.secondsLeft == 0: "انتهت الراحة. ابدأ حين تستعد"
        case .resting where previousState == .resting: restTimerLabel
        case .resting: "\(restFinishedText). راحة \(rest.total.counted(.second))"
        case .skipped: "تخطّيت \(exercise.name)"
        case .summary: "\(summaryHeadline). \(summaryTitle)"
        }
    }

    private var countingAnnouncement: String? {
        switch previousState {
        case .positioning: "\(CoachText.ready) \(exercise.reminder)"
        case .lostFrame: "\(CoachText.visibleAgain). \(remainingText)"
        case .paused, .resting: "نعدّ الآن. \(positionText)"
        default: nil        // quiet between reps
        }
    }

    /// The team's coach speaks the position, the numbers and "I see you again".
    private var isSaidByCoach: Bool {
        switch state {
        case .positioning, .counted, .lostFrame: true
        case .counting: previousState == .positioning || previousState == .lostFrame
        default: false
        }
    }
}
