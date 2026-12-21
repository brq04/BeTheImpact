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
        var reps: Int
        var target: Int
        var cueText: String
        var isError: Bool
        var setDone: Bool
    }

    var exerciseName: String
}
