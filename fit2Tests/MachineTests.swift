import Foundation
import Testing
@testable import fit2

/// The machine explanations, the recorded voices, and which way the phone should turn.
@MainActor
struct MachineTests {
    @Test func catalogHasThirteenMachinesWithUniqueKeys() {
        #expect(MachineCatalog.all.count == 13)
        #expect(Set(MachineCatalog.all.map(\.key)).count == 13)
    }

    @Test func modelNamesAreFoundWhateverTheCase() {
        #expect(MachineCatalog.machine(forModelClass: "Leg Press")?.name == "دفع الرجلين")
        #expect(MachineCatalog.machine(forModelClass: "treadmill") == nil)
    }

    @Test func everyMachineHasItsRecordedIntroInTheApp() {
        for machine in MachineCatalog.all {
            let url = Bundle.main.url(forResource: machine.introVoiceFile, withExtension: "mp3")
            #expect(url != nil, "missing \(machine.introVoiceFile).mp3")
        }
    }

    @Test func voiceFileNamesFollowTheModelNames() {
        let press = MachineCatalog.machine(forModelClass: "leg press")
        #expect(press?.introVoiceFile == "machine_leg_press")
        #expect(press?.guideVoiceFile == "machine_leg_press_guide")
    }

    // MARK: - Aiming

    @Test func centredAndBigEnoughIsReady() {
        let aim = MachineAim(offset: 0.05, area: 0.3)
        #expect(aim.isCentered)
        #expect(aim.hint == .hold)
    }

    @Test func offCentreTellsTheUserWhichWayToTurn() {
        #expect(MachineAim(offset: 0.2, area: 0.3).hint == .turnRight)
        #expect(MachineAim(offset: -0.2, area: 0.3).hint == .turnLeft)
    }

    @Test func aSmallMachineAsksToMoveCloser() {
        let aim = MachineAim(offset: 0, area: 0.1)
        #expect(!aim.isCentered)
        #expect(aim.hint == .moveCloser)
    }

    @Test func pulsesAreStrongestInTheMiddle() {
        #expect(MachineAim(offset: 0, area: 0.3).closeness == 1)
        #expect(MachineAim(offset: 0.5, area: 0.3).closeness == 0)
    }

    // MARK: - Flow

    @Test func flowMovesBetweenTheThreeScreens() {
        let flow = MachineFlowViewModel(speaker: SilentSpeaker(), voice: SilentVoice())
        #expect(flow.screen == .home)

        flow.showCamera()
        #expect(flow.screen == .camera)
        #expect(flow.capture != nil)

        flow.machineFound(MachineCatalog.all[0])
        #expect(flow.screen == .detail)
        #expect(flow.detail?.machine == MachineCatalog.all[0])
        #expect(flow.capture == nil)

        flow.showHome()
        #expect(flow.isHome)
        #expect(flow.detail == nil)
    }

    @Test func introPlaysOnlyOncePerScreen() {
        let voice = SilentVoice()
        let detail = MachineDetailViewModel(machine: MachineCatalog.all[0], voice: voice, speaker: SilentSpeaker())
        detail.appeared()
        detail.appeared()
        #expect(voice.introCount == 1)
    }

    @Test func secondTapOnTheGuideStopsIt() {
        let voice = SilentVoice()
        let detail = MachineDetailViewModel(machine: MachineCatalog.all[0], voice: voice, speaker: SilentSpeaker())
        detail.toggleGuide()
        #expect(voice.guideCount == 1)
        #expect(detail.isGuidePlaying)

        detail.toggleGuide()
        #expect(!detail.isGuidePlaying)
        #expect(voice.guideCount == 1)
    }
}

// MARK: - Fakes

private final class SilentSpeaker: MachineSpeaking {
    var isSpeaking = false
    func speak(_ text: String) {}
    func announce(_ text: String) {}
    func stop() {}
}

private final class SilentVoice: MachineVoicePlaying {
    var isPlaying = false
    var introCount = 0
    var guideCount = 0

    func playIntro(of machine: Machine) { introCount += 1 }
    func playGuide(of machine: Machine) { guideCount += 1; isPlaying = true }
    func stop() { isPlaying = false }
}
