// التعرف على الجهاز: الموديل داخل الجوال بدون إنترنت، وقراءة اللوحة بـ Vision.
// بيانات التدريب: Bangkit Academy, gym equipment object detection (CC BY 4.0)
import SwiftUI
import Combine
import UIKit
import CoreImage
import CoreText
@preconcurrency import CoreML
@preconcurrency import Vision
@preconcurrency import AVFoundation

nonisolated struct GymPrediction: Sendable {
    let x: Double          // منتصف الجهاز، من 0 (يسار) إلى 1 (يمين)
    let y: Double          // من 0 (فوق) إلى 1 (تحت)
    let width: Double
    let height: Double
    let confidence: Double
    let name: String
    var rival: String? = nil   // جهاز ثاني قريب منه في الاحتمال
}

/// كيف عرفنا الجهاز
enum GymCertainty: Sendable {
    case plate   // قرا الاسم المكتوب
    case shape   // الشكل واضح جدا، بشروط صارمة
    case guess   // تخمين، لازم يتأكد
}

/// يشغل الموديل داخل الجوال
nonisolated final class GymLocalModel: @unchecked Sendable {
    private let model: VNCoreMLModel
    private let gate: VNCoreMLModel?       // الحارس: جهاز نادي أو لا
    private static let queue = DispatchQueue(label: "gym.model", qos: .userInitiated)

    private init(model: VNCoreMLModel, gate: VNCoreMLModel?) {
        self.model = model
        self.gate = gate
    }

    private static func loadModel(_ name: String) -> VNCoreMLModel? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "mlmodelc"),
              let core = try? MLModel(contentsOf: url) else { return nil }
        return try? VNCoreMLModel(for: core)
    }

    /// احتمال إن المقصوص جهاز نادي، أو nil إذا الحارس غير موجود
    func gymProbability(_ image: CGImage, box: GymPrediction) async -> Double? {
        guard let gate else { return nil }
        return await withCheckedContinuation { continuation in
            Self.queue.async {
                let request = VNCoreMLRequest(model: gate)
                request.imageCropAndScaleOption = .centerCrop
                guard let crop = Self.grayCrop(image, box: box),
                      (try? VNImageRequestHandler(cgImage: crop, options: [:]).perform([request])) != nil,
                      let labels = request.results as? [VNClassificationObservation] else {
                    continuation.resume(returning: 0)
                    return
                }
                continuation.resume(returning: Double(labels.first { $0.identifier == "gym" }?.confidence ?? 0))
            }
        }
    }

    /// نفس القص والرمادي المستخدم في تدريب الحارس
    private static func grayCrop(_ image: CGImage, box: GymPrediction) -> CGImage? {
        let imageWidth = Double(image.width)
        let imageHeight = Double(image.height)
        let width = box.width * 1.15 * imageWidth
        let height = box.height * 1.15 * imageHeight
        let rect = CGRect(x: box.x * imageWidth - width / 2, y: box.y * imageHeight - height / 2,
                          width: width, height: height)
            .intersection(CGRect(x: 0, y: 0, width: imageWidth, height: imageHeight))
            .integral
        guard let crop = image.cropping(to: rect),
              let context = CGContext(data: nil, width: crop.width, height: crop.height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(),
                                      bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return nil }
        context.draw(crop, in: CGRect(x: 0, y: 0, width: crop.width, height: crop.height))
        return context.makeImage()
    }

    static func load() async -> GymLocalModel? {
        await withCheckedContinuation { continuation in
            queue.async {
                guard let model = loadModel("GymModel") else {
                    continuation.resume(returning: nil)
                    return
                }
                continuation.resume(returning: GymLocalModel(model: model, gate: loadModel("GymGate")))
            }
        }
    }

    /// يقرا الكتابة اللي في الصورة، داخل الجوال وبدون إنترنت
    static func readText(_ image: CGImage) async -> [String] {
        await withCheckedContinuation { continuation in
            queue.async {
                let request = VNRecognizeTextRequest()
                request.recognitionLevel = .accurate
                request.recognitionLanguages = ["en-US"]
                request.usesLanguageCorrection = true
                try? VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
                let lines = (request.results ?? [])
                    .sorted { $0.boundingBox.midY > $1.boundingBox.midY }
                    .compactMap { $0.topCandidates(1).first }
                    .filter { $0.confidence >= 0.5 }
                    .map(\.string)
                continuation.resume(returning: lines)
            }
        }
    }

    /// يرجع nil إذا فشل التشغيل
    func detect(_ image: CGImage) async -> [GymPrediction]? {
        await withCheckedContinuation { continuation in
            Self.queue.async {
                let request = VNCoreMLRequest(model: self.model)
                request.imageCropAndScaleOption = .scaleFill
                do {
                    try VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
                } catch {
                    continuation.resume(returning: nil)
                    return
                }
                let objects = request.results as? [VNRecognizedObjectObservation]
                continuation.resume(returning: objects?.compactMap { object in
                    guard let label = object.labels.first else { return nil }
                    let second = object.labels.dropFirst().first
                    return GymPrediction(x: Double(object.boundingBox.midX),
                                      y: 1 - Double(object.boundingBox.midY),
                                      width: Double(object.boundingBox.width),
                                      height: Double(object.boundingBox.height),
                                      confidence: Double(label.confidence),
                                      name: label.identifier,
                                      rival: (second?.confidence ?? 0) >= 0.1 ? second?.identifier : nil)
                })
            }
        }
    }
}

@MainActor
final class GymDetector: NSObject, ObservableObject,
                         @preconcurrency AVCaptureVideoDataOutputSampleBufferDelegate {
    @Published var hint = String(localized: "وجّه الجوال على لوحة الجهاز")
    @Published var machine: Machine?
    private(set) var certainty = GymCertainty.plate

    let session = AVCaptureSession()

    private var model: GymLocalModel?
    private let minConfidence = 0.6            // ارفعها إذا كان يغلط كثير
    private let sureConfidence = 0.90          // متوسط الثقة عشان نعتمد الشكل بدون لوحة (في الاختبار: ولا غلطة)
    private let lowestConfidence = 0.85        // ولا لقطة وحدة أقل من كذا
    /// أجهزة يخلط بينها الموديل، فدايم تحتاج اللوحة
    private let lookAlikes: [String: String] = [
        "seated dip machine": "chest press machine",
        "chest press machine": "seated dip machine",
        "arm curl machine": "reg curl machine",
        "reg curl machine": "arm curl machine",
    ]
    private let gateConfidence = 0.9           // أقل منها نعتبره مو جهاز
    private let manualConfidence = 0.45        // عند الضغط على زر التصوير
    private let stableFrames = 7               // لازم يتفق على نفس الجهاز 7 مرات ورا بعض
    private let frameInterval: TimeInterval = 0.2
    private let hintRepeat: TimeInterval = 4

    private let sessionQueue = DispatchQueue(label: "gym.camera")
    private let imageContext = CIContext()
    private let haptic = UIImpactFeedbackGenerator(style: .medium)
    private var isRunning = false
    private var isConfigured = false
    private var isBusy = false
    private var runID = 0
    private var manualRequested = false
    private var lastFrame = Date.distantPast
    private var lastHintAt = Date.distantPast
    private var spokenHint = ""
    private var previousName: String?
    private var sameCount = 0
    private var confidenceSum = 0.0
    private var lowestSeen = 1.0
    private var rivalSeen: String?
    private var lastName = ""
    private var nameCount = 0
    private let sameNameFrames = 3             // لازم يقرا نفس الاسم 3 مرات ورا بعض
    private var strongLook: (key: String, at: Date)?
    private var closeness: Double?             // 1 = الجهاز في النص
    private var pulseTask: Task<Void, Never>?

    func start() async {
        guard !isRunning else { return }
        isRunning = true
        runID += 1
        let id = runID
        machine = nil
        previousName = nil
        sameCount = 0
        closeness = nil
        nameCount = 0
        strongLook = nil
        manualRequested = false
        isBusy = false

        if model == nil { model = await GymLocalModel.load() }
        guard isRunning, id == runID else { return }
        let allowed = await AVCaptureDevice.requestAccess(for: .video)
        guard isRunning, id == runID else { return }
        guard allowed else {
            isRunning = false
            say(String(localized: "اسمح للتطبيق باستخدام الكاميرا من الإعدادات"), force: true)
            return
        }
        guard isConfigured || configureCamera() else {
            isRunning = false
            say(String(localized: "ما قدرت أشغل الكاميرا"), force: true)
            return
        }
        UIApplication.shared.isIdleTimerDisabled = true
        let session = self.session
        sessionQueue.async { session.startRunning() }
        say(String(localized: "وجّه الجوال على لوحة الجهاز"), force: true)
        startPulses()
    }

    func stop() {
        guard isRunning else { return }
        isRunning = false
        pulseTask?.cancel()
        UIApplication.shared.isIdleTimerDisabled = false
        let session = self.session
        sessionQueue.async { session.stopRunning() }
    }

    func captureNow() {
        manualRequested = true
        say(String(localized: "لحظة، أشوف الجهاز"), force: true)
    }

    private func configureCamera() -> Bool {
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: camera) else { return false }
        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: .main)

        session.beginConfiguration()
        defer { session.commitConfiguration() }
        // دقة أعلى عشان يقرا الكتابة من بعيد
        session.sessionPreset = session.canSetSessionPreset(.hd1920x1080) ? .hd1920x1080 : .high
        guard session.canAddInput(input), session.canAddOutput(output) else { return false }
        session.addInput(input)
        session.addOutput(output)
        if let connection = output.connection(with: .video), connection.isVideoRotationAngleSupported(90) {
            connection.videoRotationAngle = 90
        }
        isConfigured = true
        return true
    }

    /// النبضات تسرع كل ما صار الجهاز أقرب للنص
    private func startPulses() {
        pulseTask?.cancel()
        pulseTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                var wait = 200
                if let closeness = self.closeness {
                    self.haptic.impactOccurred(intensity: CGFloat(0.5 + 0.5 * closeness))
                    wait = Int(900 - 750 * closeness)
                }
                try? await Task.sleep(for: .milliseconds(wait))
            }
        }
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        guard isRunning, !isBusy, Date().timeIntervalSince(lastFrame) >= frameInterval,
              let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let ciImage = CIImage(cvPixelBuffer: buffer)
        guard let cgImage = imageContext.createCGImage(ciImage, from: ciImage.extent) else { return }
        lastFrame = Date()
        isBusy = true
        let id = runID
        let isManual = manualRequested
        manualRequested = false
        Task {
            // أول شيء نقرا الاسم المكتوب، لأنه مو تخمين
            let names = MachineNames.match(await GymLocalModel.readText(cgImage))
            guard id == runID, isRunning else { return }
            if !isManual, handleNames(names) {
                isBusy = false
                return
            }
            var predictions = await model?.detect(cgImage) ?? []
            // أكبر جسم لازم يمر على الحارس قبل ما نصدّق إنه جهاز
            if var best = predictions.max(by: { $0.width * $0.height < $1.width * $1.height }),
               let probability = await model?.gymProbability(cgImage, box: best) {
                // إذا فيه مربع ثاني لجهاز مختلف بثقة عالية، نعتبره منافس
                if best.rival == nil,
                   let other = predictions.first(where: { $0.name != best.name && $0.confidence >= 0.5 }) {
                    best.rival = other.name
                }
                predictions = probability >= gateConfidence ? [best] : []
            }
            guard id == runID else { return }
            isBusy = false
            guard isRunning else { return }
            handle(predictions, isManual: isManual)
        }
    }

    /// يرجع true إذا تعامل مع الكتابة وما نحتاج نخمّن من الشكل
    private func handleNames(_ names: Set<String>) -> Bool {
        guard names.count <= 1 else {
            nameCount = 0
            say(String(localized: "مكتوب أكثر من جهاز. قرّب الجوال من لوحة وحدة"))
            return true
        }
        guard let key = names.first, let found = Machine.all[key] else {
            nameCount = 0
            return false
        }
        nameCount = key == lastName ? nameCount + 1 : 1
        lastName = key
        guard nameCount >= sameNameFrames else {
            say(String(localized: "لقيت كتابة، ثبّت الجوال"))
            return true
        }
        // إذا الشكل قبل شوي كان يشبه جهاز ثاني بقوة، ما نجزم
        let conflicts = strongLook.map { $0.key != key && Date().timeIntervalSince($0.at) < 3 } ?? false
        finish(found, certainty: conflicts ? .guess : .plate)
        return true
    }

    private func handle(_ predictions: [GymPrediction], isManual: Bool) {
        let threshold = isManual ? manualConfidence : minConfidence
        let known = predictions.filter {
            $0.confidence >= threshold && Machine.all[$0.name.lowercased()] != nil
        }
        guard let best = known.max(by: { $0.width * $0.height < $1.width * $1.height }),
              let found = Machine.all[best.name.lowercased()] else {
            closeness = nil
            previousName = nil
            sameCount = 0
            say(isManual ? String(localized: "ما عرفته. قرّب من لوحة الجهاز، أو اسأل أحد") : String(localized: "ما أشوف اسم جهاز، لفّ الجوال ببطء"),
                force: isManual)
            return
        }

        if best.name == previousName {
            sameCount += 1
            confidenceSum += best.confidence
            lowestSeen = min(lowestSeen, best.confidence)
        } else {
            sameCount = 1
            confidenceSum = best.confidence
            lowestSeen = best.confidence
            rivalSeen = nil
        }
        if let rival = best.rival, Machine.all[rival.lowercased()] != nil { rivalSeen = rival.lowercased() }
        previousName = best.name

        // سالب = يسار، موجب = يمين
        let offset = best.x - 0.5
        let area = best.width * best.height
        closeness = max(0, 1 - abs(offset) * 2)

        // الشكل يعتمد بدون لوحة بس إذا تحققت كل الشروط الصارمة
        let key = best.name.lowercased()
        let looksRight = sameCount >= stableFrames
            && confidenceSum / Double(sameCount) >= sureConfidence
            && lowestSeen >= lowestConfidence
        let isCentered = abs(offset) < 0.15 && area > 0.15
        let partner = rivalSeen ?? lookAlikes[key]
        if isManual {
            finish(found, certainty: .guess)
        } else if isCentered && looksRight && partner == nil {
            finish(found, certainty: .shape)
        } else if isCentered && sameCount >= stableFrames,
                  let partner, let other = Machine.all[partner] {
            strongLook = (key, Date())
            say(String(localized: "يشبه \(found.name) أو \(other.name). قرّب من اللوحة عشان أقرا اسمه"))
        } else if offset >= 0.15 {
            say(String(localized: "لفّ الجوال شوي لجهة يمينك"))
        } else if offset <= -0.15 {
            say(String(localized: "لفّ الجوال شوي لجهة يسارك"))
        } else if area <= 0.15 {
            say(String(localized: "مدّ الجوال لقدام شوي"))
        } else if sameCount >= stableFrames {
            say(String(localized: "ما عرفته. وجّه الكاميرا على الجهاز كامل، أو قرّب من اللوحة"))
        } else {
            say(String(localized: "ثبّت الجوال"))
        }
    }

    private func finish(_ found: Machine, certainty: GymCertainty) {
        stop()
        self.certainty = certainty
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        machine = found
    }

    private func say(_ text: String, force: Bool = false) {
        hint = text
        let elapsed = Date().timeIntervalSince(lastHintAt)
        guard force || (text != spokenHint && elapsed > 2) || elapsed > hintRepeat else { return }
        spokenHint = text
        lastHintAt = Date()
        Speaker.shared.announce(text)
    }
}
