import SwiftUI
import Combine
import UIKit
import CoreImage
import CoreText
@preconcurrency import CoreML
@preconcurrency import Vision
@preconcurrency import AVFoundation

/// خط IBM Plex Sans Arabic، ويكبر مع إعداد حجم الخط في الجوال
enum GymAppFont {
    static let register: Void = {
        for weight in ["Regular", "Medium", "SemiBold", "Bold"] {
            if let url = Bundle.main.url(forResource: "IBMPlexSansArabic-\(weight)", withExtension: "ttf") {
                _ = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }
    }()
}

extension Font {
    static let appTitle = Font.custom("IBMPlexSansArabic-Bold", size: 28, relativeTo: .title)
    static let appHeading = Font.custom("IBMPlexSansArabic-SemiBold", size: 20, relativeTo: .title3)
    static let appStrong = Font.custom("IBMPlexSansArabic-SemiBold", size: 17, relativeTo: .body)
    static let appBody = Font.custom("IBMPlexSansArabic-Regular", size: 17, relativeTo: .body)
    static let appNote = Font.custom("IBMPlexSansArabic-Regular", size: 15, relativeTo: .subheadline)
    static let appTab = Font.custom("IBMPlexSansArabic-Medium", size: 12, relativeTo: .caption)
}

extension Color {
    static let ink = Color(red: 0.055, green: 0.055, blue: 0.06)
    static let surface = Color(red: 0.115, green: 0.115, blue: 0.125)
    static let studio = Color(red: 0.90, green: 0.90, blue: 0.905)
    static let hairline = Color.white.opacity(0.10)
    static let accentOrange = Color(red: 1.0, green: 0.50, blue: 0.22)
    /// يصير أبيض إذا شغّل الشخص "زيادة التباين"
    static let softText = Color(uiColor: UIColor { traits in
        traits.accessibilityContrast == .high ? .white : UIColor(white: 0.74, alpha: 1)
    })
}
