import SwiftUI

struct HomeView: View {
    @State var viewModel: HomeViewModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            ScrollView {
                VStack(spacing: 8) {
                    HomeHeroCard(content: viewModel.card, onButtonTap: viewModel.cardButtonTapped,
                                 onEditPlan: viewModel.editPlan)

                    if let activity = viewModel.activity {
                        ActivityCard(activity: activity, onAddHealth: onAddHealth)
                    }

                    VStack(alignment: .leading, spacing: 0) {
                        if let title = viewModel.rowsTitle {
                            Text(title)
                                .font(.title3.weight(.bold))
                                .padding(.top, 12)
                                .accessibilityAddTraits(.isHeader)
                        }
                        ForEach(Array(viewModel.rows.enumerated()), id: \.element.id) { index, row in
                            if index > 0 {
                                Divider()
                            }
                            HomeRowView(row: row) { viewModel.rowTapped(row) }
                        }
                    }
                }
                .padding(.horizontal)
            }
            // No title on the screen: the card and the tab say it. The back button still uses it.
            .navigationTitle("تمريني")
            .toolbarVisibility(.hidden, for: .navigationBar)
            // Keeps the list from scrolling behind the clock.
            .safeAreaInset(edge: .top, spacing: 8) {
                Color.clear.frame(height: 0).background(.black)
            }
            .navigationDestination(for: HomeRoute.self, destination: screen)
        }
        .onAppear { viewModel.connectWatch() }
        .task(id: viewModel.healthQuery) { await viewModel.followHealth() }
        .onChange(of: scenePhase) {
            if scenePhase == .active {
                viewModel.refreshToday()
                viewModel.publishIdleToWatch()
            }
        }
        .onChange(of: viewModel.isWorkoutPresented) {
            if !viewModel.isWorkoutPresented { viewModel.publishIdleToWatch() }
        }
        .onChange(of: viewModel.plan.id) { viewModel.publishIdleToWatch() }
        .fullScreenCover(isPresented: $viewModel.isWorkoutPresented) {
            if let workout = viewModel.workout {
                TrainingView(viewModel: workout,
                             onFinish: viewModel.finishWorkout,
                             onLeave: viewModel.leaveWorkout)
                    .appEnvironment()
            }
        }
    }

    /// `nil` when there is nothing to ask for, which hides the line.
    private var onAddHealth: (() -> Void)? {
        guard viewModel.canAddHealth else { return nil }
        return { Task { await viewModel.addHealth() } }
    }

    @ViewBuilder
    private func screen(for route: HomeRoute) -> some View {
        switch route {
        case .planPicker(let plan):
            PlanPickerView(store: viewModel.store, selection: plan, onSave: viewModel.choosePlan)
        case .plan:
            PlanView(today: viewModel.todayPlan, buttonTitle: viewModel.planButtonTitle,
                     onExplain: { viewModel.explain(exerciseID: $0) },
                     onStart: { viewModel.startWorkout() })
        case .explanation(let exercise):
            LearnView(exercise: exercise, buttonTitle: viewModel.card.buttonTitle,
                      onStart: { viewModel.startWorkout(afterReading: exercise) })
                .navigationTitle("الشرح")
                .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview("لا خطة") { HomeView(viewModel: .preview(.noPlan)).appEnvironment() }
#Preview("لم يبدأ") { HomeView(viewModel: .preview(.ready)).appEnvironment() }
#Preview("في المنتصف") { HomeView(viewModel: .preview(.inProgress)).appEnvironment() }
#Preview("أنهى") { HomeView(viewModel: .preview(.done)).appEnvironment() }
