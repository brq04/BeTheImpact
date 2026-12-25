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

    var guideSymbol: String { CoachText.symbol(for: instruction) }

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
            WorkoutFeedback(bannerText: "احتُسبت", bannerSymbol: "checkmark", tone: .success, hint: remainingText)
        case .wrong where fix.isEmpty:      // the camera did not say why
            WorkoutFeedback(bannerText: "لم تُحتسب", bannerSymbol: "xmark", tone: .error, hint: "أعد العدّة.")
        case .wrong:
            WorkoutFeedback(bannerText: fix, bannerSymbol: "xmark", tone: .error, hint: "لم تُحتسب. أعدها.")
        case .unsure:
            WorkoutFeedback(bannerText: "لم أرَ الحركة جيدًا", bannerSymbol: "eye",
                            hint: "لم أحتسبها، وليس لأنها خاطئة.", canCountManually: true)
        default:
            WorkoutFeedback(hint: repsDone == 0 ? CoachText.ready : exercise.reminder)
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
            return PlanExercise(id: item.id, name: item.name, detail: detail, picture: item.picture, status: status,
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

    // MARK: - Rest texts

    /// The word under the number: "ثانية" under 42, "ثوانٍ" under 5.
    var restUnitText: String {
        (3...10).contains(rest.secondsLeft % 100) ? CountedNoun.second.few : CountedNoun.second.many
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

    /// Says exactly what comes next: "ابدأ المجموعة 3", "التالي: شرح لانجز", or "ابدأ لانجز" for one the user knows.
    var nextButtonTitle: String {
        if isNextSetSameExercise { return "ابدأ المجموعة \((setNumber + 1).arabic)" }
        let name = nextExercise?.name ?? ""
        return isNextExerciseNew ? "التالي: شرح \(name)" : "ابدأ \(name)"
    }

    var nextButtonSymbol: String { !isNextSetSameExercise && isNextExerciseNew ? "arrow.forward" : "play.fill" }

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

    /// "14 دقيقة", and the calories once Health is connected.
    var summaryFootnote: String {
        [summary.minutes.counted(.minute), summary.calories?.counted(.calorie)].compactMap { $0 }.joined(separator: " · ")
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
        case .wrong: "لم تُحتسب. \(fix.isEmpty ? "أعد العدّة." : fix)"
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

    /// Only a wrong rep interrupts. Everything else waits, so it never cuts off a button being read.
    var isAnnouncementUrgent: Bool { state == .wrong }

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
