import Foundation
import UIKit
import Testing
@testable import fit2

/// The machine explanations and the names printed on the machines.
struct MachineTests {
    @Test func thirteenMachinesEachWithThreeSteps() {
        #expect(Machine.all.count == 13)
        for machine in Machine.all.values { #expect(machine.steps.count == 3) }
    }

    @Test func everyMachineHasAPrintedNameAndTheKeysMatch() {
        #expect(Set(MachineNames.printed.keys) == Set(Machine.all.keys))
    }

    @Test func aPrintedNameFindsItsMachine() {
        #expect(MachineNames.match(["LEG PRESS"]) == ["leg press"])
        #expect(MachineNames.match(["Seated", "Row"]) == ["seated cable rows"])
        #expect(MachineNames.match(["LEG EXTENSIONS"]) == ["leg extension"])
    }

    @Test func textThatIsNotAMachineFindsNothing() {
        #expect(MachineNames.match(["Welcome to the gym", "No phones"]).isEmpty)
    }

    @Test func theSpokenGuideNamesTheMachineAndItsSteps() throws {
        let machine = try #require(Machine.all["leg press"])
        let guide = machine.spokenGuide
        #expect(guide.contains(machine.name))
        for step in machine.steps { #expect(guide.contains(step.title)) }
    }

    @Test func everyMachineHasItsRecordedVoiceAndPicture() {
        for machine in Machine.all.values {
            #expect(Bundle.main.url(forResource: machine.voiceFile, withExtension: "mp3") != nil, "missing \(machine.voiceFile)")
            #expect(UIImage(named: machine.imageName) != nil, "missing \(machine.imageName)")
        }
    }
}
