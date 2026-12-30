import Testing
@testable import fit2

/// Plans the user makes, together with Home and the profile. Nothing here touches the real data.
@MainActor
struct CustomPlanTests {
    private func makePlan(in store: DataStore, _ ids: [String] = ["bicep_curl", "squat"]) -> TrainingPlan {
        store.saveCustomPlan(id: nil, name: "خطة الصباح", exerciseIDs: ids)
    }

    @Test func aNewPlanIsOfferedNextToTheReadyOnes() {
        let store = DataStore.emptyPreview
        let plan = makePlan(in: store)
        #expect(store.plans == TrainingPlan.choices + [plan])

        let home = HomeViewModel(store: store)
        #expect(home.rows[0].title == "خطة الصباح")         // the user's own plan before the ready ones
        home.rowTapped(home.rows[0])
        #expect(home.path == [.planPicker(plan)])
    }

    @Test func homeAndTheProfileShowTheChosenPlan() {
        let store = DataStore.emptyPreview
        let home = HomeViewModel(store: store)
        home.choosePlan(makePlan(in: store))
        #expect(home.state == .ready)
        #expect(home.card.title == "خطة الصباح")
        #expect(home.todayPlan.exercises.map(\.name) == ["تمرين البايسبس", "سكوات"])
        #expect(ProfileViewModel(store: store).planText == "خطة الصباح")
        #expect(store.todaySnapshot.duration == 10.counted(.minute))
    }

    @Test func aFinishedWorkoutKeepsItsPlanAfterARename() {
        let store = DataStore.emptyPreview
        let plan = makePlan(in: store)
        store.choose(plan)
        let progress = finished(plan)
        store.save(progress, in: store.startSession(plan))
        store.saveCustomPlan(id: plan.id, name: "خطة المساء", exerciseIDs: plan.exercises.map(\.id))
        let home = HomeViewModel(store: store)
        #expect(home.state == .done)
        #expect(home.card.summary != nil)       // not "you changed your plan"
    }

    @Test func deletingTheChosenPlanAsksForAnother() {
        let store = DataStore.emptyPreview
        let plan = makePlan(in: store)
        store.choose(plan)
        store.deleteCustomPlan(id: plan.id)
        #expect(HomeViewModel(store: store).state == .noPlan)
    }

    @Test func changingTheExercisesDropsTheUnfinishedWorkout() {
        let store = DataStore.emptyPreview
        let plan = makePlan(in: store)
        store.choose(plan)
        store.save(WorkoutProgress(repsDone: 4, correctInSet: 4), in: store.startSession(plan))
        #expect(HomeViewModel(store: store).state == .inProgress)

        store.saveCustomPlan(id: plan.id, name: plan.title, exerciseIDs: ["squat"])
        #expect(HomeViewModel(store: store).state == .ready)
    }

    /// Every rep of the plan, counted without the camera.
    private func finished(_ plan: TrainingPlan) -> WorkoutProgress {
        let workout = TrainingViewModel(plan: plan, state: .counting)
        while workout.state != .summary {
            switch workout.state {
            case .resting: workout.startNextSet()
            case .learning: workout.startPositioning()
            case .positioning: workout.positionReady()
            default:
                workout.countRep()
                workout.completeFeedback()
            }
        }
        return workout.progress
    }
}
