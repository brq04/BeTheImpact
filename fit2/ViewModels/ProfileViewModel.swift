import Foundation
import Observation

/// The profile tab: the user's card, name and plan. The views ask it, and it asks the store.
@Observable
final class ProfileViewModel {
    // Changing the name
    var isNamePresented = false
    var newName = ""

    let store: DataStore       // the plan screen needs it for the plans the user made

    init(store: DataStore) {
        self.store = store
    }

    // MARK: - Card

    var name: String { store.profile.name }
    var totals: ProfileTotals { store.totals }

    /// An empty card has nothing to share.
    var hasCardToShare: Bool { totals.workouts > 0 }

    // MARK: - Name

    var nameText: String { name.isEmpty ? String(localized: "أضف اسمك") : name }

    func editName() {
        newName = name
        isNamePresented = true
    }

    func saveName() { store.rename(newName) }

    // MARK: - Plan

    var plan: TrainingPlan? { store.currentPlan }
    var planText: String { plan?.title ?? String(localized: "اختر خطتك") }

    func choosePlan(_ plan: TrainingPlan) { store.choose(plan) }

    // MARK: - Language

    // تعديل: اختيار لغة التطبيق من داخل التطبيق، بدل إعدادات الآيفون.
    // نحفظ اللغة في نفس المكان اللي يحفظ فيه iOS لغة التطبيق (AppleLanguages)،
    // فتتغير كل النصوص والاتجاه وصوت المدرب لما ينفتح التطبيق مرة ثانية.
    var isLanguagePresented = false
    var isLanguageNoticePresented = false

    /// The two languages, each written in its own language so anyone can find theirs.
    let languages: [(code: String, name: String)] = [("ar", "العربية"), ("en", "English")]

    var languageText: String { Locale.appIsArabic ? "العربية" : "English" }

    /// Said in both languages, because the app still shows the old one until it opens again.
    let languageNotice = "ستتغير اللغة عند فتح التطبيق مرة أخرى.\nThe language will change when you reopen the app."

    func editLanguage() { isLanguagePresented = true }

    func chooseLanguage(_ code: String) {
        let current = Locale.appIsArabic ? "ar" : "en"
        guard code != current else { return }
        UserDefaults.standard.set([code], forKey: "AppleLanguages")
        isLanguageNoticePresented = true
    }

    // MARK: - Level

    private(set) var level = FitnessLevel.saved

    func chooseLevel(_ level: FitnessLevel) {
        self.level = level
        FitnessLevel.saved = level
    }
}
