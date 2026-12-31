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

    /// The same for VoiceOver, without a sign it would read out: "3 مجموعات، في كل مجموعة 12 عدّة"
    var spokenDetail: String {
        String(localized: "\(sets.counted(.set))، في كل مجموعة \(target.counted(.rep))")
    }

    /// "أمام الفخذ والأرداف، والبطن للثبات"
    var musclesText: String {
        let main = muscles.map(\.name).formatted(.list(type: .and).locale(.app))
        let steady = support.map(\.name).formatted(.list(type: .and).locale(.app))
        return String(localized: "\(main)، و\(steady) للثبات")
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
                String(localized: "ادفع الأرض، ثم ارجع")],
        reminder: String(localized: "انزل بصدرك نحو الأرض ببطء"),
        picture: ExercisePicture(name: "PushUp", shape: .wide, thumbnailIsStart: true))

    static let lunge = TrainingExercise(
        id: "lunge", name: String(localized: "لانجز"),
        muscles: [.quads, .glutes], support: [.abs],
        steps: [String(localized: "قف، ثم خذ خطوة كبيرة إلى الأمام"),
                String(localized: "انزل حتى تقترب ركبتك الخلفية من الأرض"),
                String(localized: "ادفع بقدمك الأمامية، ثم ارجع")],
        reminder: String(localized: "انزل حتى تقترب ركبتك الخلفية من الأرض"),
        picture: ExercisePicture(name: "Lunge"))

    static let deadlift = TrainingExercise(
        id: "deadlift", name: String(localized: "ديدلفت"),
        muscles: [.hamstrings, .glutes], support: [.lowerBack],
        steps: [String(localized: "قف والوزن في يديك أمام فخذيك"),
                String(localized: "ادفع وركيك إلى الخلف، وانزل بظهر مستقيم"),
                String(localized: "ارجع واقفًا")],
        reminder: String(localized: "ادفع وركيك إلى الخلف، وظهرك مستقيم"),
        picture: ExercisePicture(name: "Deadlift"))

    static let shoulderPress = TrainingExercise(
        id: "shoulder_press", name: String(localized: "ضغط الأكتاف"),
        muscles: [.shoulders, .triceps], support: [.abs],
        steps: [String(localized: "أمسك الوزن عند كتفيك"),
                String(localized: "ادفعه فوق رأسك حتى تمتد ذراعاك"),
                String(localized: "أنزله ببطء إلى كتفيك")],
        reminder: String(localized: "ادفع الوزن حتى تمتد ذراعاك"),
        picture: ExercisePicture(name: "ShoulderPress", shape: .tall, thumbnailIsStart: true))

    static let row = TrainingExercise(
        id: "dumbbell_row", name: String(localized: "تجديف بالوزن"),
        muscles: [.upperBack, .biceps], support: [.lowerBack],
        steps: [String(localized: "انحنِ إلى الأمام بظهر مستقيم، والوزن في يدك"),
                String(localized: "اسحبه نحو خصرك"),
                String(localized: "أنزله ببطء")],
        reminder: String(localized: "اسحب الوزن نحو خصرك"),
        picture: ExercisePicture(name: "Row"))

    static let curl = TrainingExercise(
        id: "bicep_curl", name: String(localized: "تمرين البايسبس"),
        muscles: [.biceps], support: [.abs],
        steps: [String(localized: "قف ومرفقاك ملاصقان لجسمك"),
                String(localized: "ارفع الوزن نحو كتفك"),
                String(localized: "أنزله ببطء")],
        reminder: String(localized: "ارفع الوزن، ومرفقاك ملاصقان لجسمك"),
        picture: ExercisePicture(name: "Curl", shape: .tall))
}

extension TrainingExercise {
    /// Every exercise the user can put in a plan.
    static let all: [TrainingExercise] = [.squat, .pushUp, .lunge, .deadlift, .shoulderPress, .row, .curl]

    static func with(id: String) -> TrainingExercise? { all.first { $0.id == id } }

    var amount: ExerciseAmount { ExerciseAmount(sets: sets, reps: target) }

    /// The same exercise with the sets and reps the user chose.
    func applying(_ amount: ExerciseAmount?) -> TrainingExercise {
        guard let amount else { return self }
        var copy = self
        copy.sets = amount.sets
        copy.target = amount.reps
        return copy
    }

    var needsDumbbells: Bool { ["deadlift", "shoulder_press", "dumbbell_row", "bicep_curl"].contains(id) }

    /// One line for the exercise list.
    var summary: String {
        switch id {
        case "squat": String(localized: "تنزل كأنك تجلس على كرسي، ثم تقف")
        case "push_up": String(localized: "تدفع الأرض بيديك وجسمك مستقيم")
        case "lunge": String(localized: "تخطو خطوة للأمام وتثني ركبتيك")
        case "deadlift": String(localized: "تنحني من الورك وظهرك مستقيم، ثم تقف")
        case "shoulder_press": String(localized: "ترفع الوزن فوق رأسك حتى تمتد ذراعاك")
        case "dumbbell_row": String(localized: "تسحب الوزن نحو خصرك وظهرك مستقيم")
        case "bicep_curl": String(localized: "ترفع الوزن نحو كتفك ومرفقك ثابت")
        default: ""
        }
    }
}
