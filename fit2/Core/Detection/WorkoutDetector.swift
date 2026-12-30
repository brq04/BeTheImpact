import Combine
import Foundation
import UIKit

/// The real camera behind the workout. It replaces the demo counter.
///
/// It owns the `PoseCamera` and only talks to `TrainingViewModel` through the seven camera functions
/// (`guidePosition`, `positionReady`, `countRep`, `rejectRep`, `flagUnsureRep`, `loseBody`, `findBody`).
/// Nothing is recorded: frames are analysed live and shown on the screen, then dropped.
@MainActor
final class WorkoutDetector: ObservableObject {
    let camera = PoseCamera()

    private weak var viewModel: TrainingViewModel?
    private var cancellables = Set<AnyCancellable>()
    private var isCameraStarted = false
    private var wasPositioning = false
    private var muteAfter: Date?
    private var lastAnnouncedEvent = -1

    // Rep counters of the engine. Only the growth is used, so a rep is never counted twice.
    private var lastReps = 0
    private var lastIncomplete = 0
    private var lastFormFaults = 0
    /// Right after the exercise changes the engine may still send one old frame, so events wait a moment.
    private var ignoreEventsUntil = Date.distantPast

    // Body in or out of the picture (same signal the voice coach uses)
    private var isBodyVisible = true
    private var bodyChangedAt = Date()
    private let lostAfter: TimeInterval = 1.0
    private let foundAfter: TimeInterval = 0.5

    /// Runs while the workout screen is open.
    func run(_ viewModel: TrainingViewModel) async {
        attach(viewModel)
        while !Task.isCancelled {
            tick(viewModel)
            try? await Task.sleep(for: .milliseconds(100))
        }
        detach()
    }

    // MARK: - Wiring

    private func attach(_ viewModel: TrainingViewModel) {
        self.viewModel = viewModel
        viewModel.isVoiceAvailable = camera.voiceAvailable
        // "Restart the guide": say the explanation again at once
        viewModel.onGuideRestart = { [weak self] in self?.replayGuide() }
        viewModel.onSkipExplanation = { [weak self] in self?.camera.skipIntro() }
        cancellables.removeAll()

        // Every frame
        camera.$engine
            .sink { [weak self] state in self?.handle(state) }
            .store(in: &cancellables)

        // What the coach says while the user gets into position
        camera.$lastCue
            .dropFirst()
            .sink { [weak self] text in self?.coachSpoke(text) }
            .store(in: &cancellables)

        // The coach decided the position is right
        camera.$isSettingUp
            .removeDuplicates()
            .sink { [weak self] isSettingUp in
                guard !isSettingUp, self?.viewModel?.state == .positioning else { return }
                // The user is still settling into place: movements in the next seconds are not reps
                self?.ignoreEventsUntil = Date().addingTimeInterval(2)
                self?.viewModel?.positionReady()
            }
            .store(in: &cancellables)
    }

    private func detach() {
        cancellables.removeAll()
        camera.stop()
        isCameraStarted = false
        viewModel = nil
    }

    // MARK: - Every 0.1 second: what the screen asks of the camera

    private func tick(_ viewModel: TrainingViewModel) {
        updateMute(viewModel)
        speakAnnouncement(viewModel)

        let isPositioning = viewModel.state == .positioning
        if isPositioning && !wasPositioning { beginGuide(viewModel) }
        wasPositioning = isPositioning

        trackBody(viewModel)
        syncExplanation(viewModel)
    }

    /// The skip button shows only while the recorded explanation plays.
    private func syncExplanation(_ viewModel: TrainingViewModel) {
        let isBusy = viewModel.state == .positioning && camera.isIntroBusy
        if viewModel.isExplaining != isBusy { viewModel.isExplaining = isBusy }
    }

    /// Without VoiceOver nobody reads the screen changes, so the coach's voice says them.
    /// With VoiceOver on, VoiceOver says them (the screen asks for it), so nothing is said twice.
    private func speakAnnouncement(_ viewModel: TrainingViewModel) {
        guard viewModel.eventCount != lastAnnouncedEvent else { return }
        lastAnnouncedEvent = viewModel.eventCount
        guard !UIAccessibility.isVoiceOverRunning, !viewModel.isMuted, camera.voiceAvailable,
              let text = viewModel.announcement else { return }
        camera.say(text, priority: viewModel.isAnnouncementUrgent ? 3 : 2)
    }

    /// The user's mute button works at once. When the workout only leaves the camera (the last rep of a set
    /// goes straight to the rest), the coach finishes the number it is saying, so it is not cut in the middle.
    private func updateMute(_ viewModel: TrainingViewModel) {
        // Skipping an exercise stops its voice and its recorded explanation right away, not after two seconds
        if viewModel.state == .skipped {
            muteAfter = nil
            if !camera.isMuted || camera.isIntroBusy { camera.setMuted(true) }
            return
        }
        let shouldMute = viewModel.isCoachMuted
        if !shouldMute || viewModel.isMuted || viewModel.isEndConfirmPresented {
            muteAfter = nil
            if camera.isMuted != shouldMute { camera.setMuted(shouldMute) }
            return
        }
        guard !camera.isMuted else { return }
        let deadline = muteAfter ?? Date().addingTimeInterval(2)
        muteAfter = deadline
        if Date() >= deadline {
            muteAfter = nil
            camera.setMuted(true, stopSpeech: false)     // a line of the rest screen may be speaking now
        }
    }

    /// The user pressed "Restart the guide". The explanation plays again, then the position guide starts from the beginning.
    private func replayGuide() {
        guard viewModel?.state == .positioning else { return }
        ignoreEventsUntil = Date().addingTimeInterval(0.6)
        wasPositioning = true       // the screen is already on the guide, so `tick` must not start it a second time
        camera.replayIntro()
    }

    /// The screen opens the camera step: choose the exercise and guide from the beginning.
    private func beginGuide(_ viewModel: TrainingViewModel) {
        lostEpisodes = 0
        guard let exercise = ExerciseCorrection.exercise(withID: viewModel.exercise.id) else { return }
        camera.setMuted(viewModel.isCoachMuted)
        ignoreEventsUntil = Date().addingTimeInterval(0.6)
        if camera.exercise != exercise { camera.select(exercise) }
        camera.restartSetup()
        if !isCameraStarted {
            isCameraStarted = true
            camera.start()
        }
    }

    // MARK: - From the camera to the screen

    private func handle(_ state: EngineState) {
        defer {
            lastReps = state.reps
            lastIncomplete = state.incompleteReps
            lastFormFaults = state.formFaults
        }
        guard let viewModel, Date() >= ignoreEventsUntil else { return }

        if state.reps > lastReps {
            for _ in lastReps..<state.reps { viewModel.countRep() }
        }

        if state.incompleteReps > lastIncomplete {
            let definition = ExerciseLibrary.definition(for: camera.exercise)
            // Validated exercises say what to fix. The others only say "not counted, repeat it": no advice yet.
            let fix = definition.validated ? ExerciseCorrection.text(for: camera.exercise) : ""
            viewModel.rejectRep(fix: fix)
        }

        if state.formFaults > lastFormFaults {
            // The movement was deep enough but the body was in the wrong position
            let definition = ExerciseLibrary.definition(for: camera.exercise)
            let fix = definition.validated ? (ExerciseCorrection.formText(for: camera.exercise) ?? "") : ""
            viewModel.rejectRep(fix: fix)
        }
    }

    private func coachSpoke(_ text: String) {
        guard let viewModel, viewModel.state == .positioning, camera.isSettingUp else { return }
        guard text != "شرح التمرين" else { return }      // the recorded explanation, not an instruction
        viewModel.guidePosition(text)
    }

    private var lostEpisodes = 0

    private func trackBody(_ viewModel: TrainingViewModel) {
        let visible = camera.engine.signal != nil
        let now = Date()
        if visible != isBodyVisible {
            isBodyVisible = visible
            bodyChangedAt = now
        }
        let stable = now.timeIntervalSince(bodyChangedAt)

        if !visible, stable >= lostAfter, now >= ignoreEventsUntil {
            let text = lostText()
            if viewModel.isCounting || (viewModel.state == .lostFrame && viewModel.instruction != text) {
                if viewModel.isCounting { lostEpisodes += 1 }
                viewModel.loseBody(text)
            }
        } else if visible, stable >= foundAfter {
            viewModel.findBody()
        }
        // The user is back and counting again: the next time they are lost is a new problem
        if viewModel.state == .counted { lostEpisodes = 0 }
    }

    /// Tells the user what to do, with the same diagnosis the position guide uses.
    private func lostText() -> String {
        if let issue = camera.setup.issue, AudioCoach.Phrase.isPositional(issue) {
            // Lost again and again with "step back": probably a wall behind the user
            return AudioCoach.Phrase.text(for: issue, attempt: lostEpisodes)
        }
        return AudioCoach.Phrase.bodyNotVisible
    }
}
