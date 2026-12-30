import Testing
@testable import fit2

struct CameraAnnouncementTests {
    @Test func theCoachSaysTheCameraIsOnBeforeWhereToPutThePhone() {
        for exercise in [Exercise?.none] + Exercise.allCases.map(Optional.some) {
            let text = AudioCoach.Phrase.intro(for: exercise)
            #expect(text.hasPrefix(AudioCoach.Phrase.cameraOn))
        }
    }
}
