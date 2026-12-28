import Foundation
import Observation

/// The profile tab: the user's card, name and plan. The views ask it, and it asks the store.
@Observable
final class ProfileViewModel {
    // Changing the name
    var isNamePresented = false
    var newName = ""

    private let store: DataStore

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

    var plan: TrainingPlan? { store.profile.plan }
    var planText: String { plan?.title ?? String(localized: "اختر خطتك") }

    /// Changing the plan drops it, so the screen asks first.
    var hasUnfinishedWorkout: Bool { store.unfinishedSession != nil }

    func choosePlan(_ plan: TrainingPlan) { store.choose(plan) }
}
