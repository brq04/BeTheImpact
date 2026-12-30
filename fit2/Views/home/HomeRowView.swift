import SwiftUI

/// One line under the Home card. The whole line is the button.
struct HomeRowView: View {
    let row: HomeRow
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                if !isLarge {
                    ExerciseThumbnail(picture: row.picture)
                        .frame(width: 84, height: 62)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(row.title)
                        .font(.headline)
                    Text(row.detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.leading)

                Spacer(minLength: 0)

                if !isLarge {
                    Image(systemName: "chevron.forward")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 12)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .spokenLabel([row.title, row.detail].joined(separator: ". "))  // أسماء التمارين تنقال بالإنقليزي
    }
}

#Preview {
    VStack(spacing: 0) {
        ForEach(HomeViewModel.preview(.ready).rows) { HomeRowView(row: $0, action: {}) }
        ForEach(HomeViewModel.preview(.noPlan).rows) { HomeRowView(row: $0, action: {}) }
    }
    .padding()
    .appEnvironment()
}

#Preview("خط كبير جدًا") {
    ScrollView {
        ForEach(HomeViewModel.preview(.inProgress).rows) { HomeRowView(row: $0, action: {}) }
    }
    .padding()
    .appEnvironment()
    .dynamicTypeSize(.accessibility3)
}
