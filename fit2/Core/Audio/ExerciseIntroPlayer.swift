import AVFoundation

/// يشغّل الشرح الصوتي المسجّل لكل تمرين.
/// الترتيب: الشرح ← هدوء ← توجيه ضبط الوضع (AudioCoach ينتظر طول ما `isBusy` صحيحة).
///
/// لإضافة تمرين جديد: حطي ملف الـ mp3 في fit2/Audio وأضيفي سطر واحد في `files`.
final class ExerciseIntroPlayer {

    private static let files: [Exercise: String] = [
        .squat: "squat_intro",
        .curl: "bicep_curl_intro",
        .shoulderPress: "shoulder_press_intro",
        .pushUp: "push_up_intro",
        .lunge: "lunge_intro",
        .deadlift: "deadlift_intro",
        .row: "dumbbell_row_intro"
    ]

    /// ثواني هدوء بعد الشرح، عشان ما يتداخل مع صوت ضبط الوضع.
    // تعديل: صارت ٣ ثواني بعد الشرح (كانت ٦)، وبعدها يبدأ إرشاد ضبط الوضع.
    private let pauseAfter: TimeInterval = 3

    // تعديل: الشرح يبدأ بعد ثانيتين من فتح الكاميرا، على بال ما VoiceOver يقرأ زر الرجوع.
    private let delayBefore: TimeInterval = 2

    private var player: AVAudioPlayer?
    private var busyUntil: Date?

    /// صحيحة وقت تشغيل الشرح، وخلال فترة الهدوء اللي بعده.
    var isBusy: Bool {
        if player?.isPlaying == true { return true }
        return busyUntil.map { Date() < $0 } ?? false
    }

    static func hasIntro(for exercise: Exercise) -> Bool {
        files[exercise] != nil
    }

    /// يرجّع false إذا التمرين ما له تسجيل، أو ما قدر يشغّله.
    @discardableResult
    func play(for exercise: Exercise, inAnyLanguage: Bool = false) -> Bool {
        stop()
        // The recordings are Arabic only for now: in other languages the coach says the phone sentence instead.
        // The guide page asks for the recording in any language, because nothing else would explain the exercise there.
        guard inAnyLanguage || Locale.appIsArabic,
              let name = Self.files[exercise],
              let url = Bundle.main.url(forResource: name, withExtension: "mp3"),
              let newPlayer = try? AVAudioPlayer(contentsOf: url),
              newPlayer.play(atTime: newPlayer.deviceCurrentTime + delayBefore) else { return false }

        player = newPlayer
        busyUntil = Date().addingTimeInterval(delayBefore + newPlayer.duration + pauseAfter)
        return true
    }

    func stop() {
        player?.stop()
        player = nil
        busyUntil = nil
    }
}
