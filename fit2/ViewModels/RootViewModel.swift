import Observation

/// حالة التنقّل بين شاشات التطبيق (ViewModel)
@MainActor
@Observable
final class RootViewModel {
    /// الشاشات المفتوحة فوق شاشة الترحيب
    var path: [AppRoute] = []

    /// مستوى اللياقة المختار (تحتاجه الشاشات اللاحقة)
    private(set) var selectedLevel: FitnessLevel?

    private let watch: WatchHapticSending
    private let onFinish: () -> Void

    init(
        watch: WatchHapticSending = WatchHapticSender.shared,
        onFinish: @escaping () -> Void = {}
    ) {
        self.watch = watch
        self.onFinish = onFinish
    }

    /// درس الاهتزاز يظهر فقط لو الجوال مقترن بساعة
    private var includesVibrationStep: Bool {
        watch.isWatchPaired
    }

    /// عدد خطوات الـ onboarding (تنقص خطوة لو ما في ساعة)
    var totalSteps: Int {
        includesVibrationStep ? 4 : 3
    }

    /// رقم الخطوة لكل شاشة، والترقيم يتعدّل لو اختفى درس الاهتزاز
    func step(for route: AppRoute) -> Int {
        switch route {
        case .level: 1
        case .vibration: 2
        case .camera: includesVibrationStep ? 3 : 2
        case .trialIntro: includesVibrationStep ? 4 : 3
        case .accessibility: 0
        }
    }

    /// من شاشة الترحيب ("يلّا نبدأ") إلى شاشة المستوى
    func showLevel() {
        path.append(.level)
    }

    /// من شاشة المستوى إلى درس الاهتزاز (لو في ساعة) أو الكاميرا مباشرة
    func levelSelected(_ level: FitnessLevel) {
        selectedLevel = level
        path.append(includesVibrationStep ? .vibration : .camera)
    }

    /// من شاشة الاهتزاز إلى شاشة الكاميرا
    func showCamera() {
        path.append(.camera)
    }

    /// من شاشة الكاميرا إلى مقدمة التجربة
    func showTrialIntro() {
        path.append(.trialIntro)
    }

    /// من أي شاشة إلى إعدادات الوصول
    func showAccessibility() {
        path.append(.accessibility)
    }

    /// التجربة الحقيقية: ثلاث سكوات بالكاميرا، وبعدها ينتهي الـ onboarding
    var isTrialPresented = false
    private(set) var trial = TrainingViewModel(plan: .trial)

    func startTrial() {
        trial = TrainingViewModel(plan: .trial)
        isTrialPresented = true
    }

    func finishTrial() {
        isTrialPresented = false
        finish()
    }

    /// نهاية الـ onboarding: ينتقل التطبيق للشاشة الرئيسية
    func finish() {
        onFinish()
    }

    /// الرجوع للشاشة السابقة
    func goBack() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }
}
