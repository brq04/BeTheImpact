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

    var supportText: String { support.map(\.name).joined(separator: " · ") + " للثبات" }
}

extension TrainingExercise {
    static let squat = TrainingExercise(
        id: "squat", name: "سكوات",
        muscles: [.quads, .glutes], support: [.abs],
        steps: ["قف وقدماك بعرض كتفيك", "انزل كأنك تجلس على كرسي", "صدرك مرفوع، وركبتاك باتجاه أصابع قدميك"],
        reminder: "انزل كأنك تجلس على كرسي",
        picture: ExercisePicture(name: "Squat"))

    static let pushUp = TrainingExercise(
        id: "push_up", name: "تمرين الضغط", target: 8,
        muscles: [.chest, .triceps], support: [.abs],
        steps: ["يداك على الأرض أوسع من كتفيك، وجسمك خط واحد", "انزل بصدرك نحو الأرض ببطء", "ادفع الأرض وارجع"],
        reminder: "انزل بصدرك نحو الأرض ببطء",
        picture: ExercisePicture(name: "PushUp", shape: .wide, thumbnailIsStart: true))

    static let lunge = TrainingExercise(
        id: "lunge", name: "لانجز",
        muscles: [.quads, .glutes], support: [.abs],
        steps: ["قف، ثم خذ خطوة كبيرة للأمام", "انزل حتى تقترب ركبتك الخلفية من الأرض", "ادفع بقدمك الأمامية وارجع"],
        reminder: "انزل حتى تقترب ركبتك الخلفية من الأرض",
        picture: ExercisePicture(name: "Lunge"))

    static let deadlift = TrainingExercise(
        id: "deadlift", name: "ديدلفت",
        muscles: [.hamstrings, .glutes], support: [.lowerBack],
        steps: ["قف والدمبل في يديك أمام فخذيك", "ادفع وركيك للخلف وانزل بظهر مستقيم", "ارجع واقفًا"],
        reminder: "ادفع وركيك للخلف، وظهرك مستقيم",
        picture: ExercisePicture(name: "Deadlift"))

    static let shoulderPress = TrainingExercise(
        id: "shoulder_press", name: "ضغط الأكتاف",
        muscles: [.shoulders, .triceps], support: [.abs],
        steps: ["أمسك الدمبل عند كتفيك", "ادفعه فوق رأسك حتى تمتد ذراعاك", "أنزله ببطء إلى كتفيك"],
        reminder: "ادفع الدمبل حتى تمتد ذراعاك",
        picture: ExercisePicture(name: "ShoulderPress", shape: .tall, thumbnailIsStart: true))

    static let row = TrainingExercise(
        id: "dumbbell_row", name: "تجديف بالدمبل",
        muscles: [.upperBack], support: [.biceps],
        steps: ["انحنِ للأمام بظهر مستقيم، والدمبل في يدك", "اسحبه نحو خصرك", "أنزله ببطء"],
        reminder: "اسحب الدمبل نحو خصرك",
        picture: ExercisePicture(name: "Row"))

    static let curl = TrainingExercise(
        id: "bicep_curl", name: "تمرين البايسبس",
        muscles: [.biceps], support: [.abs],
        steps: ["قف ومرفقاك ملاصقان لجسمك", "ارفع الدمبل نحو كتفك", "أنزله ببطء"],
        reminder: "ارفع الدمبل، ومرفقاك ملاصقان لجسمك",
        picture: ExercisePicture(name: "Curl", shape: .tall))
}
