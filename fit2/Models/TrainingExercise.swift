import Foundation

/// One exercise as the app shows and explains it.
/// `id` and `name` are the same as `ExerciseDefinition` in the team's detection code,
/// so the camera can count every exercise in the plans.
struct TrainingExercise: Identifiable, Hashable {
    let id: String
    let name: String
    var sets = 3
    var target = 12             // reps in each set
    let muscles: [Muscle]       // work the most
    let support: [Muscle]       // help to keep balance
    let steps: [String]
    let reminder: String        // shown while counting
    let picture: ExercisePicture

    /// "3 مجموعات × 12"
    var detail: String { "\(sets.counted(.set)) × \(target.arabic)" }

    var musclesText: String { muscles.map(\.name).joined(separator: " · ") }

    var supportText: String {
        let names = support.map(\.name).joined(separator: " · ")
        return String(localized: "\(names) للثبات")
    }
}

extension TrainingExercise {
    static let squat = TrainingExercise(
        id: "squat", name: String(localized: "سكوات"),
        muscles: [.quads, .glutes], support: [.abs],
        steps: [String(localized: "قف وقدماك بعرض كتفيك"),
                String(localized: "انزل كأنك تجلس على كرسي"),
                String(localized: "صدرك مرفوع، وركبتاك باتجاه أصابع قدميك")],
        reminder: String(localized: "انزل كأنك تجلس على كرسي"),
        picture: ExercisePicture(name: "Squat"))

    static let pushUp = TrainingExercise(
        id: "push_up", name: String(localized: "تمرين الضغط"), target: 8,
        muscles: [.chest, .triceps], support: [.abs],
        steps: [String(localized: "يداك على الأرض أوسع من كتفيك، وجسمك خط واحد"),
                String(localized: "انزل بصدرك نحو الأرض ببطء"),
                String(localized: "ادفع الأرض وارجع")],
        reminder: String(localized: "انزل بصدرك نحو الأرض ببطء"),
        picture: ExercisePicture(name: "PushUp", shape: .wide, thumbnailIsStart: true))

    static let lunge = TrainingExercise(
        id: "lunge", name: String(localized: "لانجز"),
        muscles: [.quads, .glutes], support: [.abs],
        steps: [String(localized: "قف، ثم خذ خطوة كبيرة للأمام"),
                String(localized: "انزل حتى تقترب ركبتك الخلفية من الأرض"),
                String(localized: "ادفع بقدمك الأمامية وارجع")],
        reminder: String(localized: "انزل حتى تقترب ركبتك الخلفية من الأرض"),
        picture: ExercisePicture(name: "Lunge"))

    static let deadlift = TrainingExercise(
        id: "deadlift", name: String(localized: "ديدلفت"),
        muscles: [.hamstrings, .glutes], support: [.lowerBack],
        steps: [String(localized: "قف والدمبل في يديك أمام فخذيك"),
                String(localized: "ادفع وركيك للخلف وانزل بظهر مستقيم"),
                String(localized: "ارجع واقفًا")],
        reminder: String(localized: "ادفع وركيك للخلف، وظهرك مستقيم"),
        picture: ExercisePicture(name: "Deadlift"))

    static let shoulderPress = TrainingExercise(
        id: "shoulder_press", name: String(localized: "ضغط الأكتاف"),
        muscles: [.shoulders, .triceps], support: [.abs],
        steps: [String(localized: "أمسك الدمبل عند كتفيك"),
                String(localized: "ادفعه فوق رأسك حتى تمتد ذراعاك"),
                String(localized: "أنزله ببطء إلى كتفيك")],
        reminder: String(localized: "ادفع الدمبل حتى تمتد ذراعاك"),
        picture: ExercisePicture(name: "ShoulderPress", shape: .tall, thumbnailIsStart: true))

    static let row = TrainingExercise(
        id: "dumbbell_row", name: String(localized: "تجديف بالدمبل"),
        muscles: [.upperBack], support: [.biceps],
        steps: [String(localized: "انحنِ للأمام بظهر مستقيم، والدمبل في يدك"),
                String(localized: "اسحبه نحو خصرك"),
                String(localized: "أنزله ببطء")],
        reminder: String(localized: "اسحب الدمبل نحو خصرك"),
        picture: ExercisePicture(name: "Row"))

    static let curl = TrainingExercise(
        id: "bicep_curl", name: String(localized: "تمرين البايسبس"),
        muscles: [.biceps], support: [.abs],
        steps: [String(localized: "قف ومرفقاك ملاصقان لجسمك"),
                String(localized: "ارفع الدمبل نحو كتفك"),
                String(localized: "أنزله ببطء")],
        reminder: String(localized: "ارفع الدمبل، ومرفقاك ملاصقان لجسمك"),
        picture: ExercisePicture(name: "Curl", shape: .tall))
}

extension TrainingExercise {
    /// Every exercise the user can put in a plan.
    static let all: [TrainingExercise] = [.squat, .pushUp, .lunge, .deadlift, .shoulderPress, .row, .curl]

    static func with(id: String) -> TrainingExercise? { all.first { $0.id == id } }

    var needsDumbbells: Bool { ["deadlift", "shoulder_press", "dumbbell_row", "bicep_curl"].contains(id) }

    /// One line for the exercise list.
    var summary: String {
        switch id {
        case "squat": String(localized: "تنزل كأنك تجلس على كرسي، ثم تقف")
        case "push_up": String(localized: "تدفع الأرض بيديك وجسمك مستقيم")
        case "lunge": String(localized: "تخطو خطوة للأمام وتثني ركبتيك")
        case "deadlift": String(localized: "تنحني من الورك وظهرك مستقيم، ثم تقف")
        case "shoulder_press": String(localized: "ترفع الدمبل فوق رأسك حتى تمتد ذراعاك")
        case "dumbbell_row": String(localized: "تسحب الدمبل نحو خصرك وظهرك مستقيم")
        case "bicep_curl": String(localized: "ترفع الدمبل نحو كتفك ومرفقك ثابت")
        default: ""
        }
    }
}
