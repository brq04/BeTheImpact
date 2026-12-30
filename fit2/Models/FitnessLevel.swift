import SwiftUI

/// مستوى لياقة المستخدم (Model)
enum FitnessLevel: String, CaseIterable, Identifiable {
    case beginner
    case advanced

    var id: Self { self }

    /// الفرق الوحيد بين المستويين: المتمرّس يبدأ على الكاميرا مباشرة، بدون شاشة الشرح
    var skipsExplanation: Bool { self == .advanced }

    // MARK: - Texts

    var title: LocalizedStringKey {
        switch self {
        case .beginner: "مبتدئ"
        case .advanced: "متمرّس"
        }
    }

    /// The same as `title`, as a text that is already translated.
    var titleText: String {
        switch self {
        case .beginner: String(localized: "مبتدئ")
        case .advanced: String(localized: "متمرّس")
        }
    }

    var subtitle: LocalizedStringKey {
        switch self {
        case .beginner: "أشرح لك كل تمرين جديد قبل ما تبدأ"
        case .advanced: "أبدأ بالكاميرا مباشرة، بدون شرح"
        }
    }

    // MARK: - Saved choice

    private static let key = "fitnessLevel"

    /// المستوى اللي اختاره المستخدم في الـ onboarding. بدون اختيار محفوظ يكون "مبتدئ".
    static var saved: FitnessLevel {
        get { UserDefaults.standard.string(forKey: key).flatMap(FitnessLevel.init(rawValue:)) ?? .beginner }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: key) }
    }
}
