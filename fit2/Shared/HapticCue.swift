//
//  HapticCue.swift
//  ⚠️ هذا الملف مشترك بين تارقت الآيفون وتارقت الساعة.
//  فيه كل الأنواع اللي يتبادلها الجوال والساعة: التنبيهات، حالة الجلسة، وأوامر الساعة.
//

import Foundation

// MARK: - التنبيهات (كل نوع له نمط اهتزاز خاص في الساعة)

nonisolated enum HapticCue: String, CaseIterable, Sendable, Codable {
    case start        // بداية التمرين          → اهتزازة بداية
    case good         // تكرار صحيح             → نبضة وحدة
    case wrongForm    // الحركة غلط (عام)       → نبضتين قويتين
    case fixUp        // ارفع / مدّ أكثر         → نبضتين لفوق
    case goLower      // انزل أكثر               → نبضتين لتحت
    case notCounted   // الحركة ما انحسبت (بدون توجيه) → نبضة وقف
    case lost         // الجسم مو ظاهر           → اهتزازة فشل
    case found        // رجع الجسم ظاهر          → اهتزازة بداية
    case setDone      // خلصت المجموعة          → ثلاث نبضات
    case restEnding   // باقي ١٠ ثواني للراحة    → نبضتين خفيفة
    case restOver     // خلصت الراحة            → نبضة بداية قوية
    case workoutDone  // خلص التمرين كامل        → احتفال طويل

    var arabicName: String {
        switch self {
        case .start: return "يلا نبدأ"
        case .good: return "تكرار صحيح"
        case .wrongForm: return "الحركة غلط"
        case .fixUp: return "ارفع أكثر"
        case .goLower: return "انزل أكثر"
        case .notCounted: return "لم تُحسب"
        case .lost: return "ما أشوفك"
        case .found: return "أشوفك"
        case .setDone: return "خلصت المجموعة"
        case .restEnding: return "الراحة قربت تخلص"
        case .restOver: return "المجموعة الجاية"
        case .workoutDone: return "خلص التمرين"
        }
    }

    /// هل هذا التنبيه يعني تصحيح للحركة؟ (يفتح شاشة التصحيح الحمراء في الساعة)
    var isError: Bool {
        switch self {
        case .wrongForm, .fixUp, .goLower: return true
        default: return false
        }
    }
}

// MARK: - حالة الجلسة (الجوال هو المصدر، والساعة تعرضها)

nonisolated enum SessionPhase: String, Codable, Sendable {
    case ready      // جاهز
    case counting   // العدّ
    case rest       // الراحة
    case paused     // متوقف
    case done       // خلصت
}

nonisolated struct SessionSnapshot: Codable, Equatable, Sendable {
    var phase: SessionPhase = .ready
    var exerciseName: String = "سكوات"
    var reps: Int = 0            // التكرارات في المجموعة الحالية
    var repsPerSet: Int = 12
    var set: Int = 1             // رقم المجموعة الحالية
    var totalSets: Int = 3
    var restEndsAt: Date? = nil
    var restDuration: Int = 60   // بالثواني
    var goodReps: Int = 0        // كل التكرارات الصحيحة في الجلسة
    var corrections: Int = 0     // عدد التصحيحات في الجلسة
    var correctionText: String? = nil
    /// وقت الإرسال من الجوال. الساعة تتجاهل أي حالة أقدم من اللي عندها
    /// (الرسالة الفورية والـ applicationContext ممكن يوصلون بترتيب مختلف)
    var sentAt: Date? = nil
    /// Haptic cue carried with this snapshot, so the haptic always arrives together with the count.
    var cue: HapticCue? = nil
    /// Unique id of the cue (milliseconds since 1970). The watch plays each id only once.
    var cueID: Int? = nil

    var totalTarget: Int { repsPerSet * totalSets }

    func encoded() -> Data? {
        try? JSONEncoder().encode(self)
    }

    static func decode(_ data: Data) -> SessionSnapshot? {
        try? JSONDecoder().decode(SessionSnapshot.self, from: data)
    }
}

// MARK: - أوامر الساعة للجوال (أزرار الساعة)

nonisolated enum WatchCommand: String, Sendable {
    case start      // ابدأ
    case pause      // وقّف
    case resume     // كمّل
    case end        // إنهاء
    case skipRest   // تخطّي الراحة
    case finish     // تم (يرجع لشاشة جاهز)
}

// MARK: - مفاتيح الرسائل بين الجوال والساعة

nonisolated enum WatchMessageKey {
    static let snapshot = "snapshot"
    static let cue = "cue"
    static let command = "cmd"
    static let heartRate = "hr"
}
