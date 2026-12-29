import SwiftUI

/// The person doing an exercise. The pictures are drawn for Arabic, so a left-to-right language
/// mirrors them with the rest of the screen.
struct ExerciseImage: View {
    let name: String

    @Environment(\.layoutDirection) private var layoutDirection

    var body: some View {
        Image(name)
            .resizable()
            .scaleEffect(x: layoutDirection == .leftToRight ? -1 : 1)
    }
}

#Preview("عربي") {
    ExerciseImage(name: TrainingExercise.curl.picture.end)
        .scaledToFit()
        .environment(\.layoutDirection, .rightToLeft)
        .appEnvironment()
}

#Preview("إنجليزي") {
    ExerciseImage(name: TrainingExercise.curl.picture.end)
        .scaledToFit()
        .environment(\.layoutDirection, .leftToRight)
        .appEnvironment()
}
