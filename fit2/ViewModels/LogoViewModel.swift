import SwiftUI

/// حالة حركة الشعار (ViewModel)
@MainActor
@Observable
final class LogoViewModel {
    private(set) var isBreathing = false

    /// يبدأ حركة التنفّس الخفيفة ما لم يكن المستخدم مفعّلًا "تقليل الحركة"
    func startBreathing(reduceMotion: Bool) {
        guard !reduceMotion else { return }
        withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
            isBreathing = true
        }
    }
}
