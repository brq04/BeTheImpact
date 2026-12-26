//
//  WorkoutSessionController.swift  (iOS — تطبيق الجوال)
//  "عقل" الجلسة: المجموعات، التكرارات، الراحة، الإيقاف، والنهاية.
//  الجوال هو المصدر الوحيد للحالة، وكل تغيير يوصل للساعة (شاشة + اهتزاز) وينقال بالصوت.
//
//  المدخلات:
//   • من الكاميرا عن طريق WatchBridge: تكرار صحيح / تكرار ناقص / الجسم ظاهر أو لا
//   • من أزرار الساعة (أو الجوال): ابدأ، وقّف، كمّل، إنهاء، تخطّي الراحة، تم
//

import Foundation
import Combine

final class WorkoutSessionController: ObservableObject {

    static let shared = WorkoutSessionController()

    // الإعدادات الافتراضية (تتعدل لاحقاً حسب التمرين)
    let repsPerSet = 12
    let totalSets = 3
    let restSeconds = 60
    /// متى ننبّه قبل نهاية الراحة
    let restWarningSeconds = 10

    @Published private(set) var snapshot = SessionSnapshot()

    private let speech = SpeechCoach()
    private var restTimer: Timer?
    private var restWarned = false

    init() {
        snapshot.repsPerSet = repsPerSet
        snapshot.totalSets = totalSets
        snapshot.restDuration = restSeconds
        PhoneWatchConnector.shared.onCommand = { [weak self] command in
            self?.handle(command)
        }
    }

    // MARK: - أوامر (من الساعة أو من الجوال)

    func handle(_ command: WatchCommand) {
        switch command {
        case .start: start()
        case .pause: pause()
        case .resume: resume()
        case .end: end()
        case .skipRest: nextSet()
        case .finish: reset()
        }
    }

    /// تغيير التمرين يرجّع الجلسة لشاشة "جاهز"
    func setExercise(name: String) {
        stopRestTimer()
        snapshot = freshSnapshot(exerciseName: name)
        publish(cue: nil)
    }

    private func start() {
        guard snapshot.phase == .ready || snapshot.phase == .done else { return }
        stopRestTimer()
        snapshot = freshSnapshot(exerciseName: snapshot.exerciseName)
        snapshot.phase = .counting
        publish(cue: nil)
        speech.say("يلا نبدأ. \(snapshot.exerciseName). المجموعة الأولى")
       
    }

    private func pause() {
        guard snapshot.phase == .counting else { return }
        snapshot.phase = .paused
        publish(cue: nil)
        speech.say("متوقف")
    }

    private func resume() {
        guard snapshot.phase == .paused else { return }
        snapshot.phase = .counting
        publish(cue: nil)
        speech.say("كمّل")
    }

    private func end() {
        guard snapshot.phase != .ready, snapshot.phase != .done else { return }
        finishWorkout()
    }

    private func reset() {
        stopRestTimer()
        snapshot = freshSnapshot(exerciseName: snapshot.exerciseName)
        publish(cue: nil)
    }

    // MARK: - أحداث الكاميرا

    func repCompleted() {
        guard snapshot.phase == .counting else { return }
        snapshot.reps += 1
        snapshot.goodReps += 1
        snapshot.correctionText = nil

        if snapshot.reps >= snapshot.repsPerSet {
            if snapshot.set >= snapshot.totalSets {
                finishWorkout()
            } else {
                beginRest()
            }
        } else {
            publish(cue: .good)
            speech.say("\(snapshot.reps)")
        }
    }

    func incompleteRep(correction: String, cue: HapticCue) {
        guard snapshot.phase == .counting else { return }
        snapshot.corrections += 1
        snapshot.correctionText = correction
        publish(cue: cue)
        speech.say(correction, urgent: true)
    }
    /// A movement that did not reach the target and was not counted.
    /// Neutral on purpose: it says the rep was not counted, never what to change.
    func repNotCounted() {
        guard snapshot.phase == .counting else { return }
        publish(cue: .notCounted)
        speech.say("لم تُحسب")
    }
    func bodyVisibility(_ visible: Bool) {
        guard snapshot.phase == .counting else { return }
        publish(cue: visible ? .found : .lost)
        speech.say(visible ? "أشوفك" : "ما أشوفك، ارجع قدام الكاميرا", urgent: true)
    }

    // MARK: - الراحة

    private func beginRest() {
        snapshot.phase = .rest
        snapshot.restEndsAt = Date().addingTimeInterval(TimeInterval(restSeconds))
        restWarned = false
        publish(cue: .setDone)
        speech.say("أحسنت، خلصت المجموعة \(snapshot.set). راحة \(restSeconds) ثانية")

        stopRestTimer()
        restTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.restTick()
        }
    }

    private func restTick() {
        guard snapshot.phase == .rest, let endsAt = snapshot.restEndsAt else {
            stopRestTimer()
            return
        }
        let remaining = endsAt.timeIntervalSinceNow
        if remaining <= 0 {
            nextSet()
        } else if remaining <= Double(restWarningSeconds) && !restWarned {
            restWarned = true
            publish(cue: .restEnding)
            speech.say("باقي \(restWarningSeconds) ثواني")
        }
    }

    private func nextSet() {
        guard snapshot.phase == .rest else { return }
        stopRestTimer()
        snapshot.set += 1
        snapshot.reps = 0
        snapshot.restEndsAt = nil
        snapshot.correctionText = nil
        snapshot.phase = .counting
        publish(cue: .restOver)
        speech.say("المجموعة \(snapshot.set). يلا")
    }

    private func stopRestTimer() {
        restTimer?.invalidate()
        restTimer = nil
    }

    // MARK: - النهاية

    private func finishWorkout() {
        stopRestTimer()
        snapshot.phase = .done
        snapshot.restEndsAt = nil
        snapshot.correctionText = nil
        publish(cue: .workoutDone)
        speech.say("خلصت التمرين. \(snapshot.goodReps) من \(snapshot.totalTarget) عدّة صحيحة")
    }

    // MARK: - مساعدات

    private func freshSnapshot(exerciseName: String) -> SessionSnapshot {
        var s = SessionSnapshot()
        s.exerciseName = exerciseName
        s.repsPerSet = repsPerSet
        s.totalSets = totalSets
        s.restDuration = restSeconds
        return s
    }

    /// يرسل الحالة للساعة (مع اهتزاز إذا فيه تنبيه) ويحدّث الـ Live Activity
    private func publish(cue: HapticCue?) {
        PhoneWatchConnector.shared.send(snapshot, cue: cue)

        // تنبيه الـ Live Activity يطلع على الجوال (مو الساعة) لأنه مفتوح،
        // فنخليه بس للأحداث الكبيرة عشان ما يزعج مع الصوت
        let bigEvent: HapticCue? = (cue == .setDone || cue == .workoutDone) ? cue : nil
        LiveActivityManager.shared.update(reps: snapshot.reps, target: snapshot.repsPerSet, cue: bigEvent)
    }
}
