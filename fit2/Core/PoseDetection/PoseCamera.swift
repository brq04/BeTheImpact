import AVFoundation
import Vision
import Combine
import CoreImage
import UIKit

struct Joint {
    let point: CGPoint      // normalized, origin bottom-left (Vision)
    let confidence: Float
}

final class PoseCamera: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    @Published var frameImage: UIImage?
    @Published var joints: [PoseJoint: Joint] = [:]
    @Published var warning: String? = "Starting camera..."
    @Published var fps: Double = 0
    @Published var latencyMs: Double = 0
    @Published var squat = SquatState()
    @Published var curl = CurlState()
    @Published var engine = EngineState()
    @Published var setup = SetupStatus()
    @Published var isSettingUp = true
    @Published var exercise: Exercise = .squat
    @Published var videoAspect: CGFloat = 9.0 / 16.0
    @Published var isMuted = false
    @Published var lastCue = ""
    let voiceAvailable: Bool

    let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "pose.queue")
    private let request = VNDetectHumanBodyPoseRequest()
    private let analyzer = SquatAnalyzer()
    private let curlAnalyzer = BicepCurlAnalyzer()
    private let setupGuide = SetupGuide()
    private let coach = AudioCoach()
    private let engines: [Exercise: ExerciseEngine] = Dictionary(
        uniqueKeysWithValues: Exercise.allCases.map {
            ($0, ExerciseEngine(ExerciseLibrary.definition(for: $0)))
        }
    )
    private var activeExercise: Exercise = .squat   // only touched on `queue`
    private let ciContext = CIContext()
    private let threshold: Float = 0.3
    private var lastTime = CACurrentMediaTime()

    // Front camera, portrait: same orientation for Vision and for the displayed image
    private let orientation: CGImagePropertyOrientation = .leftMirrored

    private let keyJoints: [(PoseJoint, String)] = [
        (.leftShoulder, "L shoulder"), (.rightShoulder, "R shoulder"),
        (.leftHip, "L hip"), (.rightHip, "R hip"),
        (.leftKnee, "L knee"), (.rightKnee, "R knee"),
        (.leftAnkle, "L ankle"), (.rightAnkle, "R ankle")
    ]

    override init() {
        voiceAvailable = coach.voiceAvailable
        super.init()
        coach.onSpeak = { [weak self] text in self?.lastCue = text }
        coach.onSetupChange = { [weak self] value in self?.isSettingUp = value }
    }

    func select(_ newExercise: Exercise) {
        exercise = newExercise
        queue.async { self.activeExercise = newExercise }
    }

    /// `stopSpeech: false` lets the sentence that is being said finish (the coach is just not used any more).
    func setMuted(_ muted: Bool, stopSpeech: Bool = true) {
        isMuted = muted
        coach.isMuted = muted
        if muted && stopSpeech { coach.stop() }
    }

    func say(_ text: String, priority: Int = 2) { coach.say(text, priority: priority) }

    var isIntroBusy: Bool { coach.isIntroBusy }

    func skipIntro() { coach.skipIntro() }

    /// زر الإعادة: يشغّل الشرح مرة ثانية، وبعدها يبدأ ضبط الوضع من جديد.
    func replayIntro() {
        coach.replayIntro()
        queue.async { self.setupGuide.reset() }
    }

    func restartSetup() {
        coach.restartSetup()
        queue.async { self.setupGuide.reset() }
    }

    func start() {
        AVCaptureDevice.requestAccess(for: .video) { granted in
            guard granted else {
                DispatchQueue.main.async { self.warning = "Camera permission denied" }
                return
            }
            self.queue.async { self.configure() }
        }
    }

    /// Stops the camera and the voice. `start()` can open it again.
    func stop() {
        coach.stop()
        queue.async { if self.session.isRunning { self.session.stopRunning() } }
    }

    private func configure() {
        // Opened before: only run it again, never add the camera twice
        if !session.inputs.isEmpty {
            if !session.isRunning { session.startRunning() }
            return
        }
        session.beginConfiguration()
        session.sessionPreset = .hd1280x720
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else {
            DispatchQueue.main.async { self.warning = "No camera available" }
            session.commitConfiguration()
            return
        }
        session.addInput(input)

        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: queue)
        if session.canAddOutput(output) { session.addOutput(output) }
        session.commitConfiguration()
        session.startRunning()
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        guard let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let t0 = CACurrentMediaTime()

        // Upright image, exactly as Vision will see it
        let ci = CIImage(cvPixelBuffer: buffer).oriented(orientation)
        let aspect = ci.extent.width / ci.extent.height
        let image = ciContext.createCGImage(ci, from: ci.extent).map { UIImage(cgImage: $0) }

        let handler = VNImageRequestHandler(cvPixelBuffer: buffer, orientation: orientation, options: [:])
        try? handler.perform([request])
        let latency = (CACurrentMediaTime() - t0) * 1000

        let current = activeExercise
        var result: [PoseJoint: Joint] = [:]
        var message: String? = "NO BODY DETECTED"

        if let obs = request.results?.first,
           let points = try? obs.recognizedPoints(.all) {
            for (name, p) in points where p.confidence > 0 {
                result[name] = Joint(point: p.location, confidence: p.confidence)
            }
            // The all-joints warning is squat-specific; other exercises use their own checks
            let weak = keyJoints.filter { (result[$0.0]?.confidence ?? 0) < threshold }
                                .map { $0.1 }
            message = (current == .squat && !weak.isEmpty)
                ? "NOT RELIABLE: " + weak.joined(separator: ", ") : nil
        }

        let now = CACurrentMediaTime()
        let instantFPS = 1 / max(now - lastTime, 0.001)
        lastTime = now

        // Existing analyzers (unchanged)
        var squatState: SquatState?
        var curlState: CurlState?
        switch current {
        case .squat: squatState = analyzer.update(joints: result, aspect: aspect)
        case .curl:  curlState = curlAnalyzer.update(joints: result, aspect: aspect)
        default: break   // new exercises run on the engine only
        }
        // Generic engine (all exercises)
        let engineState = engines[current]?.update(joints: result, aspect: aspect)
        // Setup guidance (camera placement, distance, standing angle)
        let setupStatus = setupGuide.analyze(joints: result, aspect: aspect, exercise: current,
                                             view: ExerciseLibrary.definition(for: current).view)

        DispatchQueue.main.async {
            self.frameImage = image
            self.joints = result
            self.warning = message
            if let s = squatState { self.squat = s }
            if let c = curlState { self.curl = c }
            if let e = engineState {
                self.engine = e
                self.coach.observe(exercise: current, state: e, setup: setupStatus)
            }
            self.setup = setupStatus
            self.coach.observeSetup(status: setupStatus)
            self.videoAspect = aspect
            self.fps = 0.9 * self.fps + 0.1 * instantFPS
            self.latencyMs = 0.9 * self.latencyMs + 0.1 * latency
        }
    }
}
