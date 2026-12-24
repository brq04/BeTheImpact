import SwiftUI

/// The user picks one of the ready plans.
struct ScheduleView: View {
    let onSave: (TrainingPlan) -> Void

    @State private var selection: TrainingPlan

    init(current: TrainingPlan = .fullBody, onSave: @escaping (TrainingPlan) -> Void) {
        _selection = State(initialValue: current)
        self.onSave = onSave
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("ابدأ بجدول جاهز. ويمكنك تغييره في أي وقت.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 8)

                ForEach(TrainingPlan.allCases) { plan in
                    PlanOption(plan: plan, isSelected: selection == plan) { selection = plan }
                }
            }
            .padding()
        }
        .navigationTitle("اختر جدولك")
        .safeAreaInset(edge: .bottom) {
            AppButton(title: "احفظ جدولي") { onSave(selection) }
                .padding()
        }
    }
}

/// One ready plan. The whole card is the button.
struct PlanOption: View {
    let plan: TrainingPlan
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isSelected ? Color.brand : Color.white.opacity(0.4))

                VStack(alignment: .leading, spacing: 2) {
                    Text(plan.title)
                        .font(.headline)
                    Text(plan.exercisesText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 0)

                if !dynamicTypeSize.isAccessibilitySize {
                    BodyPair()
                        .frame(height: 88)
                }
            }
            .padding()
            .background(Color(.cardBackground), in: .rect(cornerRadius: 24))
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 24).strokeBorder(Color.brand, lineWidth: 1.5)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    NavigationStack { ScheduleView(onSave: { _ in }) }
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    NavigationStack { ScheduleView(onSave: { _ in }) }
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}

#Preview("بطاقة جدول") {
    VStack {
        PlanOption(plan: .fullBody, isSelected: true, action: {})
        PlanOption(plan: .lowerBody, isSelected: false, action: {})
    }
    .padding()
    .appEnvironment()
}
