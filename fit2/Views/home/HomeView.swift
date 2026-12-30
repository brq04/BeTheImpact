import SwiftUI

struct HomeView: View {
    @State var viewModel: HomeViewModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            ScrollView {
                VStack(spacing: 8) {
                    HomeHeroCard(content: viewModel.card, onButtonTap: viewModel.cardButtonTapped)

                    VStack(spacing: 0) {
                        ForEach(Array(viewModel.rows.enumerated()), id: \.element.id) { index, row in
                            if index > 0 {
                                Divider()
                            }
                            HomeRowView(row: row) { viewModel.rowTapped(row) }
                        }
                    }

                    if viewModel.state != .noPlan, !viewModel.volumeEditableIDs.isEmpty {
                        Button("عدّل المجموعات والعدّات", systemImage: "slider.horizontal.3") { viewModel.openPlan() }
                            .font(.body.weight(.bold))
                            .buttonStyle(.bordered)
                            .tint(.white)
                            .buttonBorderShape(.capsule)
                            .controlSize(.large)
                            .padding(.vertical, 16)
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
        case .planPicker(let plan):
            PlanPickerView(store: viewModel.store, selection: plan, onSave: viewModel.choosePlan)
        case .plan:
            PlanView(today: viewModel.todayPlan, buttonTitle: viewModel.planButtonTitle,
                     onExplain: { viewModel.explain(exerciseID: $0) },
                     editableIDs: viewModel.volumeEditableIDs,
                     onChangeVolume: { viewModel.changeVolume(exerciseID: $0, sets: $1, reps: $2) },
                     onResetVolume: { viewModel.resetVolume(exerciseID: $0) },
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
