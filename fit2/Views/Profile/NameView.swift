import SwiftUI

/// Adds or changes the user's name.
struct NameView: View {
    let store: ProfileStore

    @State private var name: String
    @Environment(\.dismiss) private var dismiss

    init(store: ProfileStore) {
        self.store = store
        _name = State(initialValue: store.profile.name)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("اسمك الأول يكفي، ويمكنك تغييره في أي وقت.")
                    .font(.body)
                    .foregroundStyle(.secondary)

                TextField("اسمك", text: $name)
                    .font(.title3)
                    .textContentType(.givenName)
                    .submitLabel(.done)
                    .padding()
                    .background(Color(.cardBackground), in: .rect(cornerRadius: 18))
            }
            .padding()
        }
        .navigationTitle("ما اسمك؟")
        .safeAreaInset(edge: .bottom) {
            AppButton(title: "احفظ اسمي", action: save)
                .padding()
        }
    }

    private func save() {
        store.profile.name = name.trimmingCharacters(in: .whitespaces)
        dismiss()
    }
}

#Preview {
    NavigationStack { NameView(store: .preview()) }
        .appEnvironment()
}
