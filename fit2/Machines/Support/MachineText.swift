import Foundation

/// Everything the machines feature says out loud or shows as a hint.
enum MachineText {
    // MARK: - Camera hints

    static let pointAtMachine = "وجّه الجوال على الجهاز"
    static let cameraDenied = "اسمح للتطبيق باستخدام الكاميرا من الإعدادات"
    static let cameraFailed = "ما قدرت أشغل الكاميرا"
    static let lookingNow = "لحظة، أشوف الجهاز"
    static let keyRejected = "مفتاح Roboflow غير مقبول"
    static let noConnection = "تعذر الاتصال، تأكد من الإنترنت"
    static let notRecognisedManual = "ما عرفته. مدّ الجوال لقدام شوي، أو لفّه للجنب"
    static let noMachine = "ما أشوف جهاز، لفّ الجوال ببطء"

    static func serverError(_ code: Int) -> String { "خطأ من الخادم رقم \(code)" }

    static func text(for hint: MachineAim.Hint) -> String {
        switch hint {
        case .turnRight: "لفّ الجوال شوي لجهة يمينك"
        case .turnLeft: "لفّ الجوال شوي لجهة يسارك"
        case .moveCloser: "مدّ الجوال لقدام شوي"
        case .hold: "ثبّت الجوال"
        }
    }

    // MARK: - Screen explanations

    static let homeHelp = "أنت في شاشة أجهزة النادي. اضغط زر صوّر الجهاز، ووجّه الجوال على الجهاز اللي قدامك. النبضات تسرع لين يصير في النص، وبعدها أعرّفك عليه وأشرح لك."

    static let captureHelp = "ارفع الجوال بالطول قدام صدرك ولفّه ببطء. النبضات تسرع كل ما صار الجهاز أقرب للنص، وأصوّره بنفسي. وتقدر تضغط زر التصوير أسفل الشاشة."

    static func detailHelp(for machine: Machine) -> String {
        "هذي شاشة شرح \(machine.name). فيها زر اسمع الشرح، ثم معلومات الجهاز وخطوات استخدامه، وآخر الشاشة زر تمرّن عليه وأعدّ معك."
    }

    /// Spoken when the machine is recognised and no recording is available.
    static func recognised(_ machine: Machine) -> String {
        "تعرّفت عليه. \(machine.introText)"
    }

    // MARK: - Key setup

    static let keyHint = "تسويها مرة وحدة، وينحفظ في جوالك."
    static let keyEmpty = "الصق المفتاح أول."
    static let keyIsPublic = "هذا المفتاح العام. انسخ Private API Key."
    static let keySaveFailed = "ما قدرت أحفظ المفتاح، جرّب مرة ثانية."

    // MARK: - Rep counter

    static let counterWords = ["واحد", "اثنين", "ثلاثة", "أربعة", "خمسة", "ستة", "سبعة", "ثمانية", "تسعة", "عشرة"]
    static let counterIntro = "خذ وضعك. نبدأ بعد شوي. وقف إذا حسيت بألم."
    static let counterDone = "خلصت عشر عدات. ممتاز."
}
