import SwiftUI

/// A small picture of the exercise, for cards and lists. It fills the frame it is given.
/// Decoration only: the name is always written next to it.
struct ExerciseThumbnail: View {
    let picture: ExercisePicture

    private var isTall: Bool { picture.shape == .tall }

    var body: some View {
        StudioBackground()
            .overlay(alignment: isTall ? .top : .center) {
                Image(picture.thumbnail)
                    .resizable()
                    .aspectRatio(contentMode: isTall ? .fill : .fit)
                    .padding(.horizontal, isTall ? 22 : 4)
                    .padding(.top, 6)
            }
            .clipShape(.rect(cornerRadius: .smallCorner))
            .accessibilityHidden(true)
    }
}

/// The soft grey light behind the pictures. Without it, black hair disappears on the black screen.
struct StudioBackground: View {
    var body: some View {
        Rectangle()
            .fill(EllipticalGradient(colors: [.white.opacity(0.36), .white.opacity(0.14)]))
            .background(.black)
    }
}

#Preview {
    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))]) {
        ForEach([TrainingExercise.squat, .pushUp, .lunge, .deadlift, .shoulderPress, .row, .curl]) { exercise in
            ExerciseThumbnail(picture: exercise.picture)
                .frame(height: 84)
        }
    }
    .padding()
    .appEnvironment()
}
