import Foundation

/// إعدادات الوصول التي يحفظها المستخدم (Model)، وتحفظ نفسها على الجوال فقط
struct AccessibilitySettings: Codable, Equatable {
    var voiceGuidance = true
    var hapticPerRep = true

    private static let key = "accessibilitySettings"

    /// يقرأ الإعدادات المحفوظة، أو القيم الافتراضية لو ما فيه شي
    static func load() -> AccessibilitySettings {
        guard let data = UserDefaults.standard.data(forKey: key),
              let settings = try? JSONDecoder().decode(AccessibilitySettings.self, from: data)
        else { return AccessibilitySettings() }
        return settings
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults.standard.set(data, forKey: Self.key)
    }
}
