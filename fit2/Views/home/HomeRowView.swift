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
                    if let tag {
                        Label(tag.text, systemImage: tag.symbol)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(tag.color)
                    }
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
        .spokenLabel(spokenText)  // تعديل: أسماء التمارين تنقال بالإنقليزي
    }

    private var spokenText: String {
        [row.title, row.spokenDetail, tag?.text].compactMap { $0 }.joined(separator: ". ")
    }

    private var tag: (text: String, symbol: String, color: Color)? {
        switch row.status {
        case .upcoming: nil
        case .here: (String(localized: "توقّفت هنا"), "pause.fill", .white)
        case .done: (String(localized: "أنجزته"), "checkmark", Color(.softCream))
        case .skipped: (String(localized: "تخطّيته"), "forward.end.fill", .white)
        }
    }
}

#Preview {
    VStack(spacing: 0) {
        ForEach(HomeViewModel.preview(.inProgress).rows) { HomeRowView(row: $0, action: {}) }
        ForEach(HomeViewModel.preview(.done).rows) { HomeRowView(row: $0, action: {}) }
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
