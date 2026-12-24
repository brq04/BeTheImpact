import SwiftUI

/// Name, totals and schedule.
struct ProfileView: View {
    let store: DataStore

    private var profile: UserProfile { store.profile }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    avatar
                    name
                    ProfileStats(totals: store.totals)
                    schedule
                }
                .padding()
            }
            .navigationTitle("حسابي")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var avatar: some View {
        Image(systemName: "person.crop.circle.fill")
            .resizable()
            .scaledToFit()
            .foregroundStyle(.secondary)
            .frame(width: 104, height: 104)
            .accessibilityHidden(true)
    }

    private var name: some View {
        NavigationLink {
            NameView(store: store)
        } label: {
            if profile.name.isEmpty {
                Label("أضف اسمك", systemImage: "plus")
                    .foregroundStyle(Color.brand)
            } else {
                HStack(spacing: 8) {
                    Text(profile.name)
                    Image(systemName: "pencil")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .font(.title2.weight(.bold))
        .buttonStyle(.plain)
        .accessibilityLabel(profile.name.isEmpty ? "أضف اسمك" : "\(profile.name). عدّل اسمك")
    }

    private var schedule: some View {
        NavigationLink {
            ScheduleEditor(store: store)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "calendar")
                    .foregroundStyle(Color.brand)
                    .accessibilityHidden(true)
                Text("الجدول")
                Spacer()
                Text(profile.plan?.title ?? "لم تختر بعد")
                    .foregroundStyle(.secondary)
                Image(systemName: "chevron.forward")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .font(.body)
            .padding()
            .background(Color(.cardBackground), in: .rect(cornerRadius: 22))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("الجدول: \(profile.plan?.title ?? "لم تختر بعد"). غيّر جدولك")
    }
}

/// Three totals in one card.
struct ProfileStats: View {
    let totals: ProfileTotals

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Side by side normally. Stacked when the user picks an accessibility text size.
    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 12)) : AnyLayout(HStackLayout())
    }

    var body: some View {
        layout {
            stat(totals.workouts.arabic, "تمارين")
            Divider()
            stat(totals.accuracy.map { "\($0.arabic)%" } ?? "—", "عدّات صحيحة")
            Divider()
            stat(totals.minutes.arabic, "دقيقة")
        }
        .padding()
        .background(Color(.cardBackground), in: .rect(cornerRadius: 22))
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.title3.weight(.bold))
                .monospacedDigit()
            Text(label)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// The schedule screen opened from the profile. Saving goes back.
private struct ScheduleEditor: View {
    let store: DataStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScheduleView(current: store.profile.plan ?? .fullBody) { plan in
            store.choose(plan)
            dismiss()
        }
    }
}

#Preview("له اسم") {
    ProfileView(store: .preview(workout: WorkoutViewModel.preview(.summary).progress)).appEnvironment()
}
#Preview("بدون اسم") { ProfileView(store: .emptyPreview).appEnvironment() }
#Preview("الإحصائيات") {
    ProfileStats(totals: ProfileTotals(workouts: 9, minutes: 240, correctReps: 85, totalReps: 100)).padding().appEnvironment()
}
#Preview("خط كبير جدًا") {
    ProfileView(store: .preview()).appEnvironment().dynamicTypeSize(.accessibility3)
}
