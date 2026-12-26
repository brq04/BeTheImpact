import Foundation
import Observation

/// Second screen: finds the machine with the camera, guides the user with voice and pulses,
/// and reports the machine it recognised.
@Observable
final class MachineCaptureViewModel {
    /// What is shown, and spoken, to the user right now.
    private(set) var hint = MachineText.pointAtMachine
    /// True when there is no saved key yet, which opens the key sheet.
    var needsKey = false

    let camera: MachineCameraService

    // Tuning
    private let minConfidence = 0.6            // raise it if it makes too many mistakes
    private let manualConfidence = 0.45        // when the user taps the capture button
    private let stableFrames = 2               // matching results in a row before it captures by itself
    private let frameInterval: TimeInterval = 0.5
    private let hintRepeat: TimeInterval = 4

    private let detector: MachineDetecting
    private let keyStore: MachineKeyStoring
    private let speaker: MachineSpeaking
    private let haptics: MachineHaptics
    private let onFound: (Machine) -> Void
    private let onClose: () -> Void

    private var apiKey = ""
    private var isRunning = false
    private var isBusy = false
    private var runID = 0
    private var manualRequested = false
    private var didSaveKey = false
    private var lastFrame = Date.distantPast
    private var lastHintAt = Date.distantPast
    private var spokenHint = ""
    private var previousName: String?
    private var sameCount = 0
    private var closeness: Double?             // 1 = the machine is in the middle
    private var pulseTask: Task<Void, Never>?

    init(
        camera: MachineCameraService = MachineCameraService(),
        detector: MachineDetecting = RoboflowMachineDetector(),
        keyStore: MachineKeyStoring = KeychainMachineKeyStore(),
        speaker: MachineSpeaking = MachineSpeaker.shared,
        haptics: MachineHaptics = SystemMachineHaptics(),
        onFound: @escaping (Machine) -> Void = { _ in },
        onClose: @escaping () -> Void = {}
    ) {
        self.camera = camera
        self.detector = detector
        self.keyStore = keyStore
        self.speaker = speaker
        self.haptics = haptics
        self.onFound = onFound
        self.onClose = onClose

        camera.wantsFrame = { [weak self] in self?.shouldProcessFrame() ?? false }
        camera.onFrame = { [weak self] frame in self?.process(frame) }
    }

    // MARK: - Screen actions

    func closeTapped() {
        onClose()
    }

    func captureTapped() {
        manualRequested = true
        say(MachineText.lookingNow, force: true)
    }

    func screenHelpTapped() {
        speaker.speak(MachineText.captureHelp)
    }

    func sceneBecameActive() {
        Task { await start() }
    }

    func sceneEnteredBackground() {
        stop()
    }

    // MARK: - Key sheet

    func keySaved() {
        didSaveKey = true
        needsKey = false
    }

    /// The sheet is gone: continue if a key was saved, otherwise leave the screen.
    func keySheetDismissed() {
        if didSaveKey {
            didSaveKey = false
            Task { await start() }
        } else {
            onClose()
        }
    }

    // MARK: - Camera

    func start() async {
        guard !isRunning, !needsKey else { return }
        guard let key = keyStore.load() else {
            needsKey = true
            return
        }
        apiKey = key
        isRunning = true
        runID += 1
        let id = runID
        previousName = nil
        sameCount = 0
        closeness = nil
        manualRequested = false
        isBusy = false

        let allowed = await camera.requestAccess()
        guard isCurrent(id) else { return }
        guard allowed else {
            isRunning = false
            say(MachineText.cameraDenied, force: true)
            return
        }
        guard camera.configureIfNeeded() else {
            isRunning = false
            say(MachineText.cameraFailed, force: true)
            return
        }
        camera.start()
        say(MachineText.pointAtMachine, force: true)
        startPulses()
    }

    func stop() {
        guard isRunning else { return }
        isRunning = false
        pulseTask?.cancel()
        camera.stop()
    }

    private func isCurrent(_ id: Int) -> Bool {
        isRunning && id == runID
    }

    /// The pulses get faster as the machine gets closer to the middle.
    private func startPulses() {
        pulseTask?.cancel()
        pulseTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                var wait = 200
                if let closeness = self.closeness {
                    self.haptics.pulse(intensity: 0.5 + 0.5 * closeness)
                    wait = Int(900 - 750 * closeness)
                }
                try? await Task.sleep(for: .milliseconds(wait))
            }
        }
    }

    // MARK: - Frames

    private func shouldProcessFrame() -> Bool {
        isRunning && !isBusy && Date().timeIntervalSince(lastFrame) >= frameInterval
    }

    private func process(_ frame: MachineFrame) {
        lastFrame = Date()
        isBusy = true
        let id = runID
        let isManual = manualRequested
        manualRequested = false
        Task {
            await detect(frame, isManual: isManual, id: id)
            if id == runID { isBusy = false }
        }
    }

    private func detect(_ frame: MachineFrame, isManual: Bool, id: Int) async {
        do {
            let result = try await detector.detect(jpeg: frame.jpeg, apiKey: apiKey)
            guard isCurrent(id) else { return }
            handle(result, imageWidth: frame.width, imageHeight: frame.height, isManual: isManual)
        } catch MachineDetectionError.unauthorized {
            guard isCurrent(id) else { return }
            closeness = nil
            stop()
            say(MachineText.keyRejected, force: true)
            needsKey = true
        } catch MachineDetectionError.server(let code) {
            guard isCurrent(id) else { return }
            closeness = nil
            say(MachineText.serverError(code), force: isManual)
        } catch {
            guard isCurrent(id) else { return }
            closeness = nil
            say(MachineText.noConnection, force: isManual)
        }
    }

    private func handle(_ result: MachineInference, imageWidth: Double, imageHeight: Double, isManual: Bool) {
        let threshold = isManual ? manualConfidence : minConfidence
        let known = result.predictions.filter {
            $0.confidence >= threshold && MachineCatalog.machine(forModelClass: $0.name) != nil
        }
        guard let best = known.max(by: { $0.width * $0.height < $1.width * $1.height }),
              let found = MachineCatalog.machine(forModelClass: best.name) else {
            closeness = nil
            previousName = nil
            sameCount = 0
            say(isManual ? MachineText.notRecognisedManual : MachineText.noMachine, force: isManual)
            return
        }

        sameCount = best.name == previousName ? sameCount + 1 : 1
        previousName = best.name

        let aim = MachineAim(prediction: best, imageWidth: imageWidth, imageHeight: imageHeight)
        closeness = aim.closeness

        if isManual || (aim.isCentered && sameCount >= stableFrames) {
            finish(found)
        } else {
            say(MachineText.text(for: aim.hint))
        }
    }

    private func finish(_ found: Machine) {
        stop()
        haptics.recognised()
        onFound(found)
    }

    private func say(_ text: String, force: Bool = false) {
        hint = text
        let elapsed = Date().timeIntervalSince(lastHintAt)
        guard force || (text != spokenHint && elapsed > 2) || elapsed > hintRepeat else { return }
        spokenHint = text
        lastHintAt = Date()
        speaker.announce(text)
    }
}
