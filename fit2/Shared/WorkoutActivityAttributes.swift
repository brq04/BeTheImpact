//
//  WorkoutActivityAttributes.swift  (iOS — تطبيق الجوال)
//  بيانات الـ Live Activity اللي تظهر على شاشة القفل وعلى الساعة (Smart Stack)
//
//  ⚠️ فيه نسخة مطابقة تماماً في مجلد FitLiveActivity — أي تعديل هنا لازم ينعاد هناك.
//     النظام يربط بين النسختين بالاسم والحقول، فلازم يكونون نفس الشي بالضبط.
//

import ActivityKit
import Foundation

nonisolated struct WorkoutActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        enum Phase: String, Codable {
            case counting   // العدّ
            case paused     // متوقف
            case resting    // الراحة
        }

        var phase: Phase
        var detail: String          // "المجموعة 2 من 3"، وفي الراحة ما بعدها
        var reps: Int
        var target: Int
        var restEndsAt: Date?       // العدّاد ينزل وحده حتى لو التطبيق مغلق
    }

    var exerciseName: String
}
