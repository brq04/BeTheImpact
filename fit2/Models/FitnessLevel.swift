import Foundation

/// مستوى لياقة المستخدم (Model)
enum FitnessLevel: CaseIterable, Identifiable {
    case beginner
    case intermediate
    case advanced

    var id: Self { self }
}
