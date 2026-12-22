//
//  WorkoutViewModel.swift
//  ViewModel for the camera workout screen.
//  Owns the camera, connects it to the session/watch bridge, and turns the
//  session state into ready-to-display text and actions for the views.
//

import SwiftUI
import Combine

/// One session button shown under the camera (mirrors the watch buttons).
struct SessionAction: Identifiable {
    let title: String
    let command: WatchCommand
    let isPrimary: Bool

    var id: String { command.rawValue }
}

final class WorkoutViewModel: ObservableObject {

    let camera: PoseCamera
    private let session: WorkoutSessionController
    private let bridge: WatchBridge
    private var cancellables = Set<AnyCancellable>()

    init(camera: PoseCamera = PoseCamera(),
         session: WorkoutSessionController = .shared,
         bridge: WatchBridge = .shared) {
        self.camera = camera
        self.session = session
        self.bridge = bridge

        // Forward changes from the models so views observing the ViewModel refresh.
        camera.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
        session.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    // MARK: - Lifecycle

    func onAppear() {
        camera.start()
        bridge.attach(camera)
    }

    // MARK: - Camera

    var frameImage: UIImage? { camera.frameImage }
    var joints: [PoseJoint: Joint] { camera.joints }
    var videoAspect: CGFloat { camera.videoAspect }

    var selectedExercise: Exercise {
        get { camera.exercise }
        set { camera.select(newValue) }
    }

    // MARK: - Session

    var statusText: String {
        let s = session.snapshot
        switch s.phase {
        case .ready: return "جاهز · \(s.totalSets) مجموعات × \(s.repsPerSet)"
        case .counting: return "المجموعة \(s.set)/\(s.totalSets) · \(s.reps) من \(s.repsPerSet)"
        case .rest: return "راحة · بعدها المجموعة \(min(s.set + 1, s.totalSets))"
        case .paused: return "متوقف · \(s.reps) من \(s.repsPerSet)"
        case .done: return "خلصت · \(s.goodReps) من \(s.totalTarget) صحيحة"
        }
    }

    var actions: [SessionAction] {
        switch session.snapshot.phase {
        case .ready:
            return [SessionAction(title: "ابدأ", command: .start, isPrimary: true)]
        case .counting:
            return [SessionAction(title: "وقّف", command: .pause, isPrimary: false)]
        case .rest:
            return [SessionAction(title: "تخطّي الراحة", command: .skipRest, isPrimary: false)]
        case .paused:
            return [SessionAction(title: "كمّل", command: .resume, isPrimary: true),
                    SessionAction(title: "إنهاء", command: .end, isPrimary: false)]
        case .done:
            return [SessionAction(title: "تم", command: .finish, isPrimary: true)]
        }
    }

    func perform(_ command: WatchCommand) {
        session.handle(command)
    }
}
