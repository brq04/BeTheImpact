import Foundation

/// The same words the team's voice coach says (`AudioCoach.Phrase`),
/// so the screen and the voice never disagree.
enum CoachText {
    static var intro: String { String(localized: "ضع الجوال عموديًا على سطح ثابت أمامك، وشاشته نحوك. سأرشدك لتقف في الوضع الصحيح.") }
    static var ready: String { String(localized: "ممتاز، وضعك صحيح. يمكنك البدء.") }
    static var bodyNotVisible: String { String(localized: "لم أتمكن من رؤية جسمك بالكامل") }
    static var visibleAgain: String { String(localized: "أراك الآن") }

    /// The big picture above an instruction. The coach sends only the sentence, so we find which of its
    /// own sentences it is. That works in any language. A sentence it does not know gets a standing figure.
    static func symbol(for instruction: String) -> String {
        spoken.first { $0.text == instruction }?.symbol ?? "figure.stand"
    }

    /// Every sentence the coach can send to the screen, with its picture.
    private static let spoken: [(text: String, symbol: String)] = {
        typealias Phrase = AudioCoach.Phrase
        var list: [(text: String, symbol: String)] = []
        for issue in SetupIssue.allCases {
            for attempt in 0...2 {
                list.append((Phrase.text(for: issue, attempt: attempt), symbol(for: issue, attempt: attempt)))
            }
        }
        let exercises: [Exercise?] = [nil, .pushUp, .curl, .squat]      // each gives a different phone sentence
        list += exercises.map { (Phrase.intro(for: $0), "iphone") }
        return list
    }()

    private static func symbol(for issue: SetupIssue, attempt: Int) -> String {
        switch issue {
        case .noBody: attempt == 0 ? "arrow.down" : "lightbulb.fill"
        case .partlyVisible: "lightbulb.fill"
        case .tooClose: attempt >= 2 ? "arrow.triangle.2.circlepath" : "arrow.down"
        case .tooFar: "arrow.up"
        case .moveRight: "arrow.right"
        case .moveLeft: "arrow.left"
        case .turnToSide, .turnMoreClockwise: "arrow.clockwise"
        case .turnBackCounterClockwise: "arrow.counterclockwise"
        case .faceCamera: "figure.stand"
        }
    }
}
