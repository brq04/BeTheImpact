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

    // MARK: - Level

    private(set) var level = FitnessLevel.saved

    func chooseLevel(_ level: FitnessLevel) {
        self.level = level
        FitnessLevel.saved = level
    }
}
