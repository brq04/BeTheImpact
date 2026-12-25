import SwiftUI

/// أنماط الخطوط الموحّدة للتطبيق، بنفس مسميات أبل.
/// كل نمط يعتمد على أحجام النظام فيتجاوب مع Dynamic Type.
/// لتخصيص نمط في كل الشاشات، غيّري قيمته هنا فقط.
enum Typography {
    static let largeTitle = Font.largeTitle     // 34
    static let title = Font.title               // 28
    static let title2 = Font.title2             // 22
    static let title3 = Font.title3             // 20
    static let headline = Font.headline         // 17 (عريض)
    static let body = Font.body                 // 17
    static let callout = Font.callout           // 16
    static let subheadline = Font.subheadline   // 15
    static let footnote = Font.footnote         // 13
    static let caption = Font.caption           // 12
    static let caption2 = Font.caption2         // 11
}
