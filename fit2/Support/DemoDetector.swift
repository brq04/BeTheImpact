import Foundation

/// Pretends to be the camera, so the workout moves on its own in the first TestFlight build.
/// Delete this file when the detection code is connected.
enum DemoDetector {
    @MainActor
    static func run(_ viewModel: WorkoutViewModel) async {
        while !Task.isCancelled {
            let isTimed = viewModel.exercise.unit == .seconds
            try? await Task.sleep(for: .seconds(isTimed ? 1 : 1.5))
            if Task.isCancelled { return }

            switch viewModel.state {
            case .counting where isTimed:
                viewModel.showCue("ثبّت وسطك", movement: "ثبات")
                viewModel.countRep()
            case .counting where viewModel.repsDone == 4 && viewModel.setNumber == 1 && !viewModel.isRepeating:
                viewModel.rejectRep(mistake: "ركبتاك مائلتان للداخل", fix: "اجعل ركبتيك على خط أصابع قدميك.")
            case .counting:
                viewModel.countRep()
            case .counted, .wrong:
                viewModel.showCue("انزل قليلًا", movement: "نزول")
            default:
                break       // paused, resting and the rest wait for the user
            }
        }
    }
}
