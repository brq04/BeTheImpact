import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("تمريني", systemImage: "flame.fill") {
                HomeView(viewModel: .preview(.ready))
            }
            Tab("أجهزة النادي", systemImage: "dumbbell.fill") {
                Text("قريبًا")
            }
            Tab("حسابي", systemImage: "person.crop.circle") {
                Text("قريبًا")
            }
        }
    }
}

#Preview {
    ContentView().appEnvironment()
}
