import Foundation

/// The two pictures of an exercise in Assets: "Squat" is "SquatStart" and "SquatEnd".
struct ExercisePicture: Hashable {
    enum Shape {
        case regular
        case tall       // small cards show only the upper body
        case wide       // the start goes above the end, not beside it
    }

    let name: String
    var shape: Shape = .regular
    var thumbnailIsStart = false    // small cards show the end, unless the start is clearer

    var start: String { name + "Start" }
    var end: String { name + "End" }
    var thumbnail: String { thumbnailIsStart ? start : end }
}
