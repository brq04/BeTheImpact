import Testing
@testable import fit2

/// VoiceOver reads these out loud, so the grammar has to be right.
@MainActor
struct ArabicCountTests {
    @Test(arguments: [(1, "دقيقة واحدة"), (2, "دقيقتان"), (3, "3 دقائق"), (10, "10 دقائق"),
                      (11, "11 دقيقة"), (100, "100 دقيقة"), (105, "105 دقائق")])
    func minutes(count: Int, text: String) {
        #expect(count.counted(.minute) == text)
    }

    @Test func restIsReadCorrectly() {
        #expect(5.counted(.second) == "5 ثوانٍ")
        #expect(60.counted(.second) == "60 ثانية")
    }

    @Test func resultsAreReadCorrectly() {
        #expect(87.counted(.correctRep) == "87 عدّة صحيحة")
        #expect(5.word(.correctRep) == "عدّات صحيحة")
        #expect(1.counted(.fixedRep) == "عدّة واحدة احتاجت تصحيحًا")
        #expect(6.counted(.fixedRep) == "6 عدّات احتاجت تصحيحًا")
        #expect(2.counted(.minuteAfterIn) == "دقيقتين")
        #expect(148.word(.workout) == "تمرين")
    }

    @Test func numbersMatchTheVoiceCoach() {
        #expect(2.arabicWord == "اثنان")
        #expect(12.arabicWord == "اثنا عشر")
        #expect(21.arabicWord == "21")
    }
}
