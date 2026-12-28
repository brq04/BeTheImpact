import Foundation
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

    @Test func theSpokenGuideNamesTheMachineAndItsSteps() {
        let guide = Machine.all["leg press"]!.spokenGuide
        #expect(guide.contains("دفع الرجلين"))
        #expect(guide.contains("أولا") && guide.contains("ثالثا"))
    }
}
