import SwiftUI

struct ContentView: View {
    @State private var store: DataStore

    init(store: DataStore = DataStore()) {
        _store = State(initialValue: store)
    }

    var body: some View {
        TabView {
            Tab("تمريني", systemImage: "figure.strengthtraining.traditional") {
                HomeView(viewModel: HomeViewModel(store: store))
            }
            Tab("أجهزة النادي", systemImage: "dumbbell.fill") {
                MachineFlowView()
            }
            Tab("حسابي", systemImage: "person.crop.circle") {
                ProfileView(store: store)
            }
        }
    }
}

#Preview("أول مرة") { ContentView(store: .emptyPreview).appEnvironment() }
#Preview("لديه خطة") { ContentView(store: .preview()).appEnvironment() }
