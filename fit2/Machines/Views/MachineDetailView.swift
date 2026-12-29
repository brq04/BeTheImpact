import SwiftUI

/// Third screen: what the machine is and how to use it.
struct MachineDetailView: View {
    @State private var viewModel: MachineDetailViewModel

    init(viewModel: MachineDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private var machine: Machine { viewModel.machine }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                hero
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(machine.name)
                            .font(.largeTitle.bold())
                            .accessibilityAddTraits(.isHeader)
                        Text(machine.summary)
                            .foregroundStyle(Color(white: 0.85))
                    }
                    Button(action: viewModel.toggleGuide) {
                        Label("اسمع الشرح", systemImage: "speaker.wave.2.fill")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 58)
                            .machinePanel(radius: 29)
                    }
                    .accessibilityHint("اضغط مرة ثانية للإيقاف")
                    facts
                    Text("كيف تستخدمه")
                        .font(.title3.bold())
                        .accessibilityAddTraits(.isHeader)
                    steps
                    MachineOrangeButton(title: "تمرّن عليه وأعدّ معك", icon: "bolt.fill",
                                        action: viewModel.startTraining)
                        .padding(.top, 8)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
        .background(MachineTheme.ink.ignoresSafeArea())
        .onAppear { viewModel.appeared() }
        .fullScreenCover(isPresented: $viewModel.isTraining) {
            MachineRepCounterView(viewModel: MachineRepCounterViewModel(machineName: machine.name))
                .foregroundStyle(.white)
                .preferredColorScheme(.dark)
        }
    }

    private var hero: some View {
        VStack(alignment: .trailing, spacing: 4) {
            HStack(spacing: 10) {
                MachineCircleButton(icon: "chevron.backward", label: "رجوع", action: viewModel.backTapped)
                Spacer()
                MachineCircleButton(icon: "camera.fill", label: "صوّر جهاز ثاني",
                                    action: viewModel.openCameraTapped)
            }
            machinePhoto
                .frame(maxWidth: .infinity)
                .frame(height: 240)
                .accessibilityHidden(true)
            Label("تعرّفت عليه", systemImage: "checkmark")
                .font(.footnote.bold())
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color.black.opacity(0.6), in: Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 20)
        .background(MachineHeroBackground())
    }

    /// صورة الجهاز في بطاقة رمادية ناعمة، والأبيض يذوب فيها
    private var machinePhoto: some View {
        let name = "machine-" + machine.key.replacingOccurrences(of: " ", with: "-")
        return ZStack {
            RadialGradient(colors: [Color(white: 0.97), Color(white: 0.86)],
                           center: .center, startRadius: 10, endRadius: 260)
            Image(name)
                .resizable()
                .scaledToFit()
                .blendMode(.multiply)
                .padding(16)
        }
        .compositingGroup()
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private var facts: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                fact("يشغّل", machine.muscles)
                fact("المقعد", machine.seat)
            }
            .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .top, spacing: 10) {
                fact("الوزن", machine.weight)
                fact("أول مرة", machine.firstTime)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func fact(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.footnote).foregroundStyle(MachineTheme.softText)
            Text(value).font(.headline)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .machinePanel()
        .accessibilityElement(children: .combine)
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(machine.steps.enumerated()), id: \.offset) { index, step in
                if index > 0 { Divider().overlay(Color.white.opacity(0.1)) }
                HStack(alignment: .top, spacing: 12) {
                    Text(["١", "٢", "٣"][min(index, 2)])
                        .font(.footnote.bold())
                        .foregroundStyle(MachineTheme.paleAccent)
                        .frame(width: 30, height: 30)
                        .background(MachineTheme.accent.opacity(0.22), in: Circle())
                    VStack(alignment: .leading, spacing: 4) {
                        Text(step.title).font(.headline)
                        Text(step.detail).font(.subheadline).foregroundStyle(MachineTheme.softText)
                    }
                }
                .padding(.vertical, 14)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .machinePanel()
    }
}

#Preview {
    MachineDetailView(viewModel: MachineDetailViewModel(machine: MachineCatalog.all[0]))
        .appEnvironment()
}
