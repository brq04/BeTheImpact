import AVFoundation

final class AudioCoach: NSObject, AVSpeechSynthesizerDelegate {
    var isMuted = false
    var onSpeak: ((String) -> Void)?
    var onSetupChange: ((Bool) -> Void)?
    let voiceAvailable: Bool
    private(set) var isSettingUp = true

    private let synthesizer = AVSpeechSynthesizer()
    private let introPlayer = ExerciseIntroPlayer()
    private let voice = AVSpeechSynthesisVoice(language: Locale.appVoiceLanguage)
    private var currentUtterance: AVSpeechUtterance?
    private var currentPriority = 0

    // Provisional timing values (seconds); tune by live testing
    private let lostDelay = 1.5          // joints lost this long before warning (running mode)
    private let warningCooldown = 8.0
    private let maxWarnings = 3
    private let restoreDelay = 1.0
    private let setupStableDelay = 1.0   // same setup issue this long before speaking it
    private let setupRepeatDelay = 6.0   // repeat an unchanged setup instruction
    private let setupMinGap = 2.0        // minimum gap between two different instructions
    private let readyHoldDelay = 1.5     // everything correct this long = ready

    private var currentExercise: Exercise?
    private var lastReps = 0

    // Running mode
    private var visibleSince: Date?
    private var notVisibleSince: Date?
    private var lastWarning = Date.distantPast
    private var warningCount = 0
    private var warned = false

    // Setup mode
    private var introPending = true
    private var pendingIssue: SetupIssue?
    private var pendingSince = Date.distantPast
    private var lastSpokenIssue: SetupIssue?
    private var sameIssueCount = 0
    private var lastSetupCue = Date.distantPast
    private var readySince: Date?

    // All spoken Arabic text lives here: edit freely.
    // Every instruction tells the user what to DO, not only what the app cannot see.
    enum Phrase {
        /// Where to put the phone: it depends on the exercise (a push-up is on the floor, the others standing).
        /// Keep the words "ضع الجوال": the screen uses them to choose the phone picture.
        static func intro(for exercise: Exercise?) -> String {
            "\(cameraOn) \(placement(for: exercise))"
        }

        /// The user must know the camera is on, and that nothing is kept.
        static var cameraOn: String { String(localized: "الكاميرا شغّالة، ولا يُحفظ أي تسجيل.") }

        private static func placement(for exercise: Exercise?) -> String {
            switch exercise {
            case .pushUp:
                return String(localized: "ضع الجوال عموديًا على الأرض، وشاشته نحوك. سأرشدك لتأخذ الوضع الصحيح.")
            case .curl, .shoulderPress:
                return String(localized: "ضع الجوال عموديًا على سطح ثابت بمستوى صدرك، وشاشته نحوك. سأرشدك لتقف في الوضع الصحيح.")
            case .squat, .lunge, .deadlift, .row:
                return String(localized: "ضع الجوال عموديًا على سطح ثابت بمستوى خصرك، وشاشته نحوك. سأرشدك لتقف في الوضع الصحيح.")
            case nil:
                return String(localized: "ضع الجوال عموديًا على سطح ثابت أمامك، وشاشته نحوك. سأرشدك لتقف في الوضع الصحيح.")
            }
        }

        static func stop(for exercise: Exercise?) -> String {
            exercise == .pushUp ? String(localized: "ثبّت هكذا.") : String(localized: "قف هكذا.")
        }
        static var ready: String { String(localized: "ممتاز، وضعك صحيح. يمكنك البدء.") }
        static var bodyNotVisible: String { String(localized: "لم أتمكن من رؤية جسمك بالكامل") }
        static var visibleAgain: String { String(localized: "أراك الآن") }

        static func text(for issue: SetupIssue, attempt: Int = 0) -> String {
            switch issue {
            case .noBody:
                return attempt == 0
                    ? String(localized: "لا أراك. ابتعد خطوتين إلى الخلف.")
                    : String(localized: "ما زلت لا أراك. تأكد أن الجوال موجه نحوك وأن الإضاءة جيدة، ثم قف أمامه.")
            case .partlyVisible: return String(localized: "أراك بصعوبة. تأكد أن الإضاءة جيدة وأن لا شيء يحجبك.")
            case .tooClose:
                // After two asks the user is probably against a wall: a wall cannot be detected,
                // but "step back" that never gets better is the sign of it.
                return attempt >= 2
                    ? String(localized: "إذا ما تقدر تبتعد، غيّر مكان الجوال أو مكانك.")
                    : String(localized: "ابتعد خطوة إلى الخلف.")
            case .tooFar: return String(localized: "اقترب خطوة إلى الأمام.")
            case .moveRight: return String(localized: "تحرك خطوة صغيرة إلى يمينك.")
            case .moveLeft: return String(localized: "تحرك خطوة صغيرة إلى يسارك.")
            case .turnToSide: return String(localized: "استدر ربع دورة، حتى يصبح جنبك نحو الجوال.")
            case .turnMoreClockwise: return String(localized: "استدر قليلًا، حتى يصبح جنبك نحو الجوال تمامًا.")
            case .turnBackCounterClockwise: return String(localized: "ارجع قليلًا، حتى يكون جنبك نحو الجوال تمامًا.")
            case .faceCamera: return String(localized: "واجه الجوال بجسمك بالكامل.")
            }
        }

        // Issues about where the user stands (used when the body is lost during the exercise)
        static func isPositional(_ issue: SetupIssue) -> Bool {
            switch issue {
            case .noBody, .partlyVisible, .tooClose, .tooFar, .moveRight, .moveLeft: return true
            default: return false
            }
        }
    }

    private static let numberWords = [
        "", "واحد", "اثنان", "ثلاثة", "أربعة", "خمسة", "ستة", "سبعة", "ثمانية", "تسعة", "عشرة",
        "أحد عشر", "اثنا عشر", "ثلاثة عشر", "أربعة عشر", "خمسة عشر", "ستة عشر",
        "سبعة عشر", "ثمانية عشر", "تسعة عشر", "عشرون"
    ]

    override init() {
        voiceAvailable = AVSpeechSynthesisVoice(language: Locale.appVoiceLanguage) != nil
        super.init()
        synthesizer.delegate = self
        // .playback keeps speech audible even when the silent switch is on
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        introPlayer.stop()
    }

    func restartSetup() { beginSetup() }

    /// A line from the workout screen (rest, summary...) for a user who does not use VoiceOver.
    /// The caller checks the user's own mute button.
    func say(_ text: String, priority: Int = 2) {
        guard voiceAvailable else { return }
        speak(text, priority: priority, force: true)
    }

    // MARK: شرح التمرين (الصوت المسجّل)

    /// True while the recorded explanation plays, and during the quiet moment after it.
    var isIntroBusy: Bool { introPlayer.isBusy }

    /// The user skips the explanation: the position guide starts at once.
    func skipIntro() { introPlayer.stop() }

    /// زر الإعادة: يشغّل الشرح مرة ثانية، وبعدها يبدأ ضبط الوضع من جديد.
    func replayIntro() {
        guard let exercise = currentExercise else { return }
        beginSetup()
        playIntro(for: exercise)
    }

    /// يشغّل شرح التمرين (إذا له تسجيل). ضبط الوضع ينتظر لين يخلص.
    private func playIntro(for exercise: Exercise) {
        guard !isMuted, introPlayer.play(for: exercise) else { return }
        onSpeak?("شرح التمرين")   // يظهر في معلومات المطوّر فوق الشاشة
    }

    private func beginSetup() {
        synthesizer.stopSpeaking(at: .immediate)
        introPlayer.stop()
        isSettingUp = true
        introPending = true
        pendingIssue = nil
        lastSpokenIssue = nil
        sameIssueCount = 0
        lastSetupCue = .distantPast
        readySince = nil
        visibleSince = nil
        notVisibleSince = nil
        warningCount = 0
        warned = false
        lastWarning = .distantPast
        onSetupChange?(true)
    }

    // MARK: Setup mode (call once per frame, main thread)

    func observeSetup(status: SetupStatus) {
        // ننتظر لين يخلص شرح التمرين وفترة الهدوء اللي بعده
        guard isSettingUp, !introPlayer.isBusy else { return }
        let now = Date()

        if introPending {
            introPending = false
            speak(Phrase.intro(for: currentExercise), priority: 3)
            lastSetupCue = now
            return
        }

        // Right after the body reaches the correct orientation: tell the user to stop turning
        if status.alignedNow {
            speak(Phrase.stop(for: currentExercise), priority: 2)
            lastSetupCue = now
            lastSpokenIssue = nil
            sameIssueCount = 0
        }

        if let issue = status.issue {
            readySince = nil
            if issue != pendingIssue { pendingIssue = issue; pendingSince = now }
            guard now.timeIntervalSince(pendingSince) >= setupStableDelay else { return }
            let gap = now.timeIntervalSince(lastSetupCue)
            let sameAsLast = issue == lastSpokenIssue
            if (sameAsLast && gap >= setupRepeatDelay) || (!sameAsLast && gap >= setupMinGap) {
                let attempt = sameAsLast ? sameIssueCount + 1 : 0
                if speak(Phrase.text(for: issue, attempt: attempt), priority: 1) {
                    lastSetupCue = now
                    lastSpokenIssue = issue
                    sameIssueCount = attempt
                }
            }
        } else {
            pendingIssue = nil
            if readySince == nil { readySince = now }
            if let since = readySince, now.timeIntervalSince(since) >= readyHoldDelay {
                if speak(Phrase.ready, priority: 2) {
                    isSettingUp = false
                    onSetupChange?(false)
                }
            }
        }
    }

    // MARK: Running mode (call once per frame, main thread)

    func observe(exercise: Exercise, state: EngineState, setup: SetupStatus) {
        let now = Date()
        let visible = state.signal != nil

        // New exercise (or first frame): reset silently and start setup
        if exercise != currentExercise {
            currentExercise = exercise
            lastReps = state.reps
            beginSetup()
            playIntro(for: exercise)   // الشرح أول، بعدها ضبط الوضع
            return
        }

        // No counting or warnings while the user is still getting into position
        if isSettingUp {
            lastReps = state.reps
            return
        }

        if visible {
            notVisibleSince = nil
            if visibleSince == nil { visibleSince = now }
            if warned, let since = visibleSince, now.timeIntervalSince(since) >= restoreDelay {
                speak(Phrase.visibleAgain, priority: 1)
                warned = false
                warningCount = 0
            }
        } else {
            visibleSince = nil
            if notVisibleSince == nil { notVisibleSince = now }
            if let lostAt = notVisibleSince,
               now.timeIntervalSince(lostAt) >= lostDelay,
               warningCount < maxWarnings,
               now.timeIntervalSince(lastWarning) >= warningCooldown {
                // Tell the user what to do, using the same diagnosis as the setup guide
                let text: String
                if let issue = setup.issue, Phrase.isPositional(issue) {
                    text = Phrase.text(for: issue, attempt: warningCount)
                } else {
                    text = Phrase.bodyNotVisible
                }
                speak(text, priority: 2)
                lastWarning = now
                warningCount += 1
                warned = true
            }
        }

        // تعديل: الصوت ما يقول رقم المحرك هنا، لأن عدّاد المحرك ما يرجع صفر بين المجموعات
        // (كان يقول "ثلاثة عشر" في أول تكرار من المجموعة الثانية).
        // الرقم صار ينقال من رقم الشاشة (repsDone) في TrainingViewModel+Texts،
        // فالصوت والشاشة والساعة كلهم يقولون نفس الرقم.
        lastReps = state.reps
    }

    /// 1 → "واحد" (or "one" in English); above 20 the digits.
    private func numberPhrase(_ n: Int) -> String { n.arabicWord }

    // A new cue interrupts the current one only if its priority is equal or higher.
    // Returns false if the cue was skipped. When muted, the flow continues silently.
    @discardableResult
    private func speak(_ text: String, priority: Int, force: Bool = false) -> Bool {
        guard force || !isMuted else { return true }
        if synthesizer.isSpeaking {
            guard priority >= currentPriority else { return false }
            synthesizer.stopSpeaking(at: .immediate)
        }
        // تعديل: أسماء التمارين تنقال بالإنقليزي. الجملة تنقسم قطع، والاسم الإنقليزي
        // ينقال بصوت إنقليزي والباقي بالصوت العربي، عشان ينطق الاسم صح.
        let runs = Locale.appIsArabic ? text.spokenNames.languageRuns : [(text: text, isEnglish: false)]
        for run in runs {
            let utterance = AVSpeechUtterance(string: run.text)
            utterance.voice = run.isEnglish ? englishVoice ?? voice : voice
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate
            currentUtterance = utterance        // the last piece: the cue ends when it ends
            synthesizer.speak(utterance)
        }
        currentPriority = priority
        onSpeak?(text)
        return true
    }

    /// The voice for the English exercise names inside an Arabic sentence.
    private let englishVoice = AVSpeechSynthesisVoice(language: "en-US")

    private func clearIfCurrent(_ utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            if self.currentUtterance === utterance {
                self.currentUtterance = nil
                self.currentPriority = 0
            }
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        clearIfCurrent(utterance)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        clearIfCurrent(utterance)
    }
}
