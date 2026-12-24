import SwiftUI

struct HomeView: View {
    @State var viewModel: HomeViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    HomeHeroCard(content: viewModel.card,
                                 progressText: viewModel.progressText,
                                 onButtonTap: viewModel.cardButtonTapped)

                    ActivityCard(activity: viewModel.activity,
                                 accuracyText: viewModel.accuracyText,
                                 summary: viewModel.activitySummary)
                }
                .padding(.horizontal)
            }
            .navigationTitle("تمريني")
        }
    }
}

#Preview("لا جدول") { HomeView(viewModel: .preview(.noSchedule)).appEnvironment() }
#Preview("لم يبدأ") { HomeView(viewModel: .preview(.ready)).appEnvironment() }
#Preview("في المنتصف") { HomeView(viewModel: .preview(.inProgress)).appEnvironment() }
#Preview("أنهى") { HomeView(viewModel: .preview(.done)).appEnvironment() }
