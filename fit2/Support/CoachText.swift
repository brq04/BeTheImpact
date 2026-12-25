import Foundation

/// The same words the team's voice coach says (`AudioCoach.Phrase`),
/// so the screen and the voice never disagree.
enum CoachText {
    static let intro = "ضع الجوال عموديًا على سطح ثابت أمامك، وشاشته نحوك. سأرشدك لتقف في الوضع الصحيح."
    static let ready = "ممتاز، وضعك صحيح. يمكنك البدء."
    static let bodyNotVisible = "لم أتمكن من رؤية جسمك بالكامل"
    static let visibleAgain = "أراك الآن"

    /// The big picture above an instruction. The coach sends only the sentence, so it is read from there.
    /// A sentence it does not know gets a standing figure.
    static func symbol(for instruction: String) -> String {
        let symbols = [("إلى يمينك", "arrow.right"), ("إلى يسارك", "arrow.left"),
                       ("اقترب", "arrow.up"), ("ابتعد", "arrow.down"),
                       ("عكس عقارب", "arrow.counterclockwise"), ("عقارب", "arrow.clockwise"),
                       ("الإضاءة", "lightbulb.fill"), ("ضع الجوال", "iphone")]
        return symbols.first { instruction.contains($0.0) }?.1 ?? "figure.stand"
    }
}
