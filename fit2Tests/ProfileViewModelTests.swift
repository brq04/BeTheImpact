import Testing
@testable import fit2

/// The profile tab. Nothing here touches the real data.
@MainActor
struct ProfileViewModelTests {
    @Test func aNewUserIsAskedForANameAndAPlan() {
        let profile = ProfileViewModel(store: .emptyPreview)
        #expect(profile.nameText == "أضف اسمك")
        #expect(profile.planText == "اختر خطتك")
        #expect(!profile.hasCardToShare)
    }

    @Test func changingTheName() {
        let profile = ProfileViewModel(store: .preview())
        profile.editName()
        #expect(profile.newName == profile.name)
        #expect(profile.isNamePresented)

        profile.newName = " سارة "
        profile.saveName()
        #expect(profile.name == "سارة")
    }

    @Test func theCardCanBeSharedAfterAWorkout() {
        let profile = ProfileViewModel(store: .preview(workout: TrainingViewModel.preview(.summary).progress))
        #expect(profile.hasCardToShare)
        #expect(profile.totals.workouts == 1)
    }

    @Test func changingThePlanAsksOnlyWhenAWorkoutIsUnfinished() {
        let profile = ProfileViewModel(store: .preview(workout: TrainingViewModel.preview(.paused).progress))
        #expect(profile.store.unfinishedSession != nil)

        profile.choosePlan(.upperBody)
        #expect(profile.plan == .upperBody)
        #expect(profile.store.unfinishedSession == nil)
    }
}
