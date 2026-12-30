import Foundation

// Everything the workout screens show or say. No logic here: it only reads the state.
extension TrainingViewModel {
    // MARK: - Navigation bar

    var screenTitle: String {
        switch state {
        case .resting: String(localized: "راحة")
        case .skipped: String(localized: "تمرين اليوم")
        case .summary: ""
        default: isEndedEarly ? "" : positionText
        }
    }

    var showsCloseButton: Bool { state != .summary && !isEndedEarly }

    var closeTitle: String { hasProgress ? String(localized: "أنهِ التمرين") : String(localized: "إغلاق") }

    var showsMuteButton: Bool { isVoiceAvailable && isWatching }

    var muteTitle: String { isMuted ? String(localized: "شغّل صوت المدرب") : String(localized: "اكتم صوت المدرب") }

    // MARK: - Camera guide texts

    var isLost: Bool { state == .lostFrame }

    var guideSymbol: String { CoachText.symbol(for: instruction) }

    var guideNote: String {
        isLost ? String(localized: "يكمل العدّ وحده حين أراك.") : String(localized: "يبدأ العدّ وحده حين يصبح وضعك صحيحًا.")
    }

    // MARK: - Counting texts

    var repsLabel: String { String(localized: "العدّة \(repsDone.arabic) من \(repsTarget.arabic)") }

    var remainingText: String {
        let remaining = max(repsTarget - repsDone, 0)
        return remaining == 0 ? String(localized: "اكتملت المجموعة") : String(localized: "باقي \(remaining.counted(.rep))")
    }

    var feedback: WorkoutFeedback {
        switch state {
        case .counted:
            WorkoutFeedback(bannerText: String(localized: "احتُسبت"), bannerSymbol: "checkmark", tone: .success, hint: remainingText)
        case .wrong where fix.isEmpty:      // the camera did not say why
            WorkoutFeedback(bannerText: String(localized: "لم تُحتسب"), bannerSymbol: "xmark", tone: .error, hint: String(localized: "أعد العدّة."))
        case .wrong:
            WorkoutFeedback(bannerText: fix, bannerSymbol: "xmark", tone: .error, hint: String(localized: "لم تُحتسب. أعدها."))
        case .unsure:
            WorkoutFeedback(bannerText: String(localized: "لم أرَ الحركة جيدًا"), bannerSymbol: "eye",
                            hint: String(localized: "لم أحتسبها، وليس لأنها خاطئة."), canCountManually: true)
        default:
            WorkoutFeedback(hint: repsDone == 0 ? CoachText.ready : exercise.reminder)
        }
    }

    // MARK: - Plan, shown after skipping an exercise

    var todayPlan: TodayPlan {
        TodayPlan(plan: plan, exercises: exercises.enumerated().map { index, item in
            let isCurrent = index == record.exerciseIndex
            let status = status(of: item, at: index)
            let finishedSets = isCurrent ? record.finishedSetsText : nil
            return PlanExercise(id: item.id, name: item.name, sets: item.sets, reps: item.target,
                                progress: finishedSets.map { String(localized: "\($0) من \(item.sets.arabic)") },
                                picture: item.picture, status: status,
                                canReturn: isCurrent && status == .skipped,
                                canChoose: !isCurrent && status != .done)
        })
    }

    private func status(of item: TrainingExercise, at index: Int) -> PlanExercise.Status {
        if record.skippedIDs.contains(item.id) { return .skipped }
        if record.isCompleted(item) || index < record.exerciseIndex { return .done }
        return index == record.nextPendingIndex(in: exercises) ? .next : .upcoming
    }

    // MARK: - Paused texts

    /// "سكوات، المجموعة 2 من 3"
    var positionText: String { plan.positionText(exerciseIndex: record.exerciseIndex, setNumber: setNumber) }

    // MARK: - Rest texts

    /// The word under the number: "ثانية" under 42, "ثوانٍ" under 5.
    var restUnitText: String { rest.secondsLeft.word(.second) }

    var restTimerLabel: String { String(localized: "باقي \(rest.secondsLeft.counted(.second)) من الراحة") }

    var restFinishedText: String {
        String(localized: "انتهت المجموعة \(setNumber.arabic) · \((record.sets.last?.correct ?? 0).arabic) من \(repsTarget.arabic) صحيحة")
    }

    var nextSetText: String {
        if isNextSetSameExercise {
            return String(localized: "المجموعة \((setNumber + 1).arabic) من \(setsTotal.arabic) · \(repsTarget.counted(.rep))")
        }
        return nextExercise.map { "\($0.name) · \($0.detail)" } ?? ""
    }

    /// Says exactly what comes next: "ابدأ المجموعة 3", "التالي: شرح لانجز", or "ابدأ لانجز" for one the user knows.
    var nextButtonTitle: String {
        if isNextSetSameExercise { return String(localized: "ابدأ المجموعة \((setNumber + 1).arabic)") }
        let name = nextExercise?.name ?? ""
        return isNextExerciseNew ? String(localized: "التالي: شرح \(name)") : String(localized: "ابدأ \(name)")
    }

    var nextButtonSymbol: String { !isNextSetSameExercise && isNextExerciseNew ? "arrow.forward" : "play.fill" }

    // MARK: - Lock screen

    /// "المجموعة 2 من 3", with the exercise when it is paused. In the rest it says what comes after it.
    var lockScreenDetail: String {
        switch state {
        case .paused: return positionText
        case .resting:
            let next = isNextSetSameExercise ? setText(setNumber + 1) : nextExercise?.name ?? ""
            return "\(String(localized: "بعدها")): \(next)"
        default: return setText(setNumber)
        }
    }

    private func setText(_ number: Int) -> String {
        String(localized: "المجموعة \(number.arabic) من \(setsTotal.arabic)")
    }

    // MARK: - End confirmation texts

    var endConfirmMessage: String {
        let saved = String(localized: "سأحفظ ما أنجزته، وتتابع الباقي لاحقًا من «تمريني».")
        guard let finishedSets = record.finishedSetsText else { return saved }
        return String(localized: "\(finishedSets) من \(exercise.name). \(saved)")
    }

    var skipOnlyTitle: String { String(localized: "تخطَّ \(exercise.name) فقط") }

    var continueTitle: String {
        nextExercise.map { String(localized: "تابع: \($0.name)") } ?? String(localized: "أنهِ التمرين")
    }

    // MARK: - Summary

    /// "أنهيت تمرين اليوم في 14 دقيقة", or that everything is saved when the user left early.
    var summaryHeadline: String {
        if isEndedEarly { return String(localized: "ما أنجزته محفوظ") }
        if plan == .trial { return String(localized: "انتهت التجربة") }
        return String(localized: "أنهيت تمرين اليوم في \(summary.minutes.counted(.minuteAfterIn))")
    }

    // MARK: - VoiceOver

    /// What VoiceOver says now. `nil` means stay quiet, so it never talks over the voice coach.
    var announcement: String? {
        if isVoiceAvailable && !isMuted && isSaidByCoach { return nil }
        if !isVoiceOverOn && isOnlyForVoiceOver { return nil }
        return switch state {
        case .learning: String(localized: "شرح \(exercise.name). ابدأ حين تستعد")
        case .positioning: instruction
        case .counting: countingAnnouncement
        case .counted: repsDone.arabicWord
        case .wrong: String(localized: "لم تُحتسب. \(fix.isEmpty ? String(localized: "أعد العدّة.") : fix)")
        case .unsure: String(localized: "لم أرَ الحركة جيدًا، فلم أحتسبها")
        case .lostFrame: String(localized: "توقّف العدّ. \(instruction)")
        case .paused where isEndedEarly: "\(summaryHeadline). \(summary.spokenScore)"
        case .paused: String(localized: "توقّف التمرين مؤقتًا")
        case .cameraDenied: String(localized: "الكاميرا غير مفعّلة. فعّلها من الإعدادات لأعدّ معك")
        case .resting where rest.secondsLeft == 0: String(localized: "انتهت الراحة. ابدأ حين تستعد")
        case .resting where previousState == .resting: restTimerLabel
        case .resting: String(localized: "\(restFinishedText). راحة \(rest.total.counted(.second))")
        case .skipped: String(localized: "تخطّيت \(exercise.name)")
        case .summary: "\(summaryHeadline). \(summary.spokenScore)"
        }
    }

    /// Only a wrong rep interrupts. Everything else waits, so it never cuts off a button being read.
    var isAnnouncementUrgent: Bool { state == .wrong }

    private var countingAnnouncement: String? {
        switch previousState {
        case .positioning: "\(CoachText.ready) \(exercise.reminder)"
        case .lostFrame: "\(CoachText.visibleAgain). \(remainingText)"
        case .paused, .resting: String(localized: "نعدّ الآن. \(positionText)")
        default: nil        // quiet between reps
        }
    }

    /// The user is next to the phone and reads these screens, or VoiceOver reads them.
    /// The coach's voice speaks only while they train away from it: the count, the corrections and the rest.
    private var isOnlyForVoiceOver: Bool {
        switch state {
        case .learning, .paused, .skipped, .summary: true
        default: false
        }
    }

    /// The team's coach speaks the position, the numbers and "I see you again".
    private var isSaidByCoach: Bool {
        switch state {
        // تعديل: شلنا .counted من هنا، عشان رقم التكرار ينقال من رقم الشاشة (repsDone)
        // مو من عدّاد المحرك. كذا الصوت والشاشة والساعة دايماً نفس الرقم.
        case .positioning, .lostFrame: true
        case .counting: previousState == .positioning || previousState == .lostFrame
        default: false
        }
    }
}
