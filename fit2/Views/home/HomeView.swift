import SwiftUI

struct HomeView: View {
    @State var viewModel: HomeViewModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            ScrollView {
                VStack(spacing: 12) {
                    HomeHeroCard(content: viewModel.card,
                                 progressText: viewModel.progressText,
                                 onButtonTap: viewModel.cardButtonTapped,
                                 onSecondButtonTap: viewModel.openPlan)

                    ActivityCard(activity: viewModel.activity,
                                 accuracyText: viewModel.accuracyText,
                                 summary: viewModel.activitySummary)
                }
                .padding(.horizontal)
            }
            .navigationTitle("تمريني")
            .navigationDestination(for: HomeRoute.self, destination: screen)
        }
        .onChange(of: scenePhase) {
            if scenePhase == .active { viewModel.refreshToday() }
        }
        .fullScreenCover(isPresented: $viewModel.isWorkoutPresented) {
            if let workout = viewModel.workout {
                TrainingView(viewModel: workout,
                             onFinish: viewModel.finishWorkout,
                             onLeave: viewModel.leaveWorkout)
                    .appEnvironment()
            }
        }
    }

    @ViewBuilder
    private func screen(for route: HomeRoute) -> some View {
        switch route {
        case .planPicker:
            PlanPickerView(store: viewModel.store, onSave: viewModel.choosePlan)
        case .plan:
            PlanView(today: viewModel.todayPlan, buttonTitle: viewModel.planButtonTitle, buttonSymbol: "arrow.forward",
                     onExplain: { viewModel.explain(exerciseID: $0) },
                     onStart: viewModel.startWorkout)
        case .explanation(let exercise):
            LearnView(exercise: exercise)
        }
    }
}

#Preview("لا خطة") { HomeView(viewModel: .preview(.noPlan)).appEnvironment() }
#Preview("لم يبدأ") { HomeView(viewModel: .preview(.ready)).appEnvironment() }
#Preview("في المنتصف") { HomeView(viewModel: .preview(.inProgress)).appEnvironment() }
#Preview("أنهى") { HomeView(viewModel: .preview(.done)).appEnvironment() }
