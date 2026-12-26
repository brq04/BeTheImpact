//
//  WatchBridge.swift  (iOS — تطبيق الجوال)
//  الجسر بين كاميرا التحليل (PoseCamera) والجلسة (WorkoutSessionController).
//  يسمع لنتائج ExerciseEngine ويحوّلها لأحداث: تكرار صحيح / تكرار ناقص (مع التصحيح) / الجسم ظاهر أو لا
//
//  الاستخدام: WorkoutViewModel.onAppear() يستدعي:
//      WatchBridge.shared.attach(camera)
//
//  ما يعدّل أي شي في كود الكاميرا، بس يسمع له.
//

import Foundation
import Combine

final class WatchBridge {

    static let shared = WatchBridge()

    private let session = WorkoutSessionController.shared
    private var cancellables = Set<AnyCancellable>()
    private var currentExercise: Exercise = .squat
    private var lastReps = 0
    private var lastIncomplete = 0
    private var needsBaseline = true

    func attach(_ camera: PoseCamera) {
        guard cancellables.isEmpty else { return }   // مرة وحدة بس
        PhoneWatchConnector.shared.activate()

        // تغيير التمرين: الجلسة ترجع "جاهز"
        camera.$exercise
            .removeDuplicates()
            .sink { [weak self] exercise in
                guard let self else { return }
                self.currentExercise = exercise
                self.needsBaseline = true
                let name = ExerciseLibrary.definition(for: exercise).nameAr
                self.session.setExercise(name: name)
                // Live Activity جديد لكل تمرين (يظهر على الساعة في الـ Smart Stack)
                LiveActivityManager.shared.start(exerciseName: name, target: self.session.repsPerSet)
            }
            .store(in: &cancellables)

        // نتيجة كل إطار من المحرك
        camera.$engine
            .sink { [weak self] state in self?.handle(state) }
            .store(in: &cancellables)

        // ظهور واختفاء الجسم (مع تأخير بسيط عشان ما يتكرر مع كل رجفة)
        camera.$warning
            .map { warning -> Bool in
                guard let w = warning else { return true }
                return !(w == "NO BODY DETECTED" || w.hasPrefix("Starting") || w.hasPrefix("No camera") || w.hasPrefix("Camera permission"))
            }
            .debounce(for: .milliseconds(800), scheduler: RunLoop.main)
            .removeDuplicates()
            .dropFirst()
            .sink { [weak self] visible in
                self?.session.bodyVisibility(visible)
            }
            .store(in: &cancellables)
    }

    private func handle(_ state: EngineState) {
        // أول إطار بعد تغيير التمرين: نسجل العدادات الحالية بدون أي حدث
        if needsBaseline {
            needsBaseline = false
            lastReps = state.reps
            lastIncomplete = state.incompleteReps
            return
        }

        // نقارن العدادات (مو نص الرسالة) عشان كل تكرار ينحسب مرة وحدة بالضبط،
        // حتى لو اختفى الجسم لحظة أو صار تكرارين ورا بعض بسرعة
        if state.reps > lastReps {
            for _ in lastReps..<state.reps { session.repCompleted() }
        }
        lastReps = state.reps

        if state.incompleteReps > lastIncomplete {
            // Corrections are only sent for exercises whose rules were validated by an expert.
            // Until then the user only hears that the rep was not counted (no advice, no red screen).
            if ExerciseLibrary.definition(for: currentExercise).validated {
                let fix = correction(for: currentExercise)
                session.incompleteRep(correction: fix.text, cue: fix.cue)
            } else {
                session.repNotCounted()
            }
        }
        lastIncomplete = state.incompleteReps
    }

    /// التصحيح المناسب لكل تمرين: النص اللي ينقال ويظهر، ونمط الاهتزاز
    private func correction(for exercise: Exercise) -> (text: String, cue: HapticCue) {
        switch exercise {
        case .squat, .lunge, .pushUp, .deadlift:
            return ("انزل أكثر", .goLower)
        case .curl:
            return ("ارفع الدمبل أكثر", .fixUp)
        case .shoulderPress:
            return ("مدّ ذراعك لفوق", .fixUp)
        case .row:
            return ("اسحب أكثر", .wrongForm)
        }
    }
}
