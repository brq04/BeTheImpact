import SwiftUI

// تعديل: أسماء التمارين تبقى بالعربي على الشاشة، بس تنقال بالإنقليزي عشان تنطق صح،
// بصوت المدرب وبـ VoiceOver. هنا قاموس الأسماء، والأدوات اللي تبدّل الاسم في أي جملة قبل ما تنقال.
// لإضافة تمرين جديد: أضيفي سطر واحد في `english`.
enum SpokenNames {
    /// The Arabic name shown on screen, and the English name that is spoken instead.
    static let english: [(arabic: String, english: String)] = [
        ("تمرين البايسبس", "Biceps curl"),
        ("تمرين الضغط", "Push-up"),
        ("ضغط الأكتاف", "Shoulder press"),
        ("تجديف بالوزن", "Weighted row"),
        ("ديدلفت", "Deadlift"),
        ("لانجز", "Lunge"),
        ("سكوات", "Squat")
    ]

    // تعديل: جمل شرح التمارين مكتوبة بدون تشكيل، فكان النطق فيها سيء.
    // هنا كل جملة ونسختها المشكّلة. الشاشة تعرض الجملة بدون تشكيل، والصوت وVoiceOver ينطقون المشكّلة.
    // لو تغيّرت جملة في TrainingExercise.swift، لازم تتغير هنا بعد، وإلا ترجع تنقال بدون تشكيل.
    static let voweled: [(written: String, spoken: String)] = [
        ("أمسك الوزن عند كتفيك", "أَمْسِكِ الوَزْنَ عِنْدَ كَتِفَيْكَ"),
        ("أنزله ببطء إلى كتفيك", "أَنْزِلْهُ بِبُطْءٍ إِلَى كَتِفَيْكَ"),
        ("أنزله ببطء", "أَنْزِلْهُ بِبُطْءٍ"),
        ("ادفع الأرض، ثم ارجع", "اِدْفَعِ الأَرْضَ، ثُمَّ ارْجِعْ"),
        ("ادفع الوزن حتى تمتد ذراعاك", "اِدْفَعِ الوَزْنَ حَتَّى تَمْتَدَّ ذِرَاعَاكَ"),
        ("ادفع بقدمك الأمامية، ثم ارجع", "اِدْفَعْ بِقَدَمِكَ الأَمَامِيَّةِ، ثُمَّ ارْجِعْ"),
        ("ادفع وركيك إلى الخلف، وانزل بظهر مستقيم", "اِدْفَعْ وَرِكَيْكَ إِلَى الخَلْفِ، وَانْزِلْ بِظَهْرٍ مُسْتَقِيمٍ"),
        ("ادفع وركيك إلى الخلف، وظهرك مستقيم", "اِدْفَعْ وَرِكَيْكَ إِلَى الخَلْفِ، وَظَهْرُكَ مُسْتَقِيمٌ"),
        ("ادفعه فوق رأسك حتى تمتد ذراعاك", "اِدْفَعْهُ فَوْقَ رَأْسِكَ حَتَّى تَمْتَدَّ ذِرَاعَاكَ"),
        ("ارجع واقفًا", "اِرْجِعْ وَاقِفًا"),
        ("ارفع الوزن نحو كتفك", "اِرْفَعِ الوَزْنَ نَحْوَ كَتِفِكَ"),
        ("ارفع الوزن، ومرفقاك ملاصقان لجسمك", "اِرْفَعِ الوَزْنَ، وَمِرْفَقَاكَ مُلَاصِقَانِ لِجِسْمِكَ"),
        ("اسحب الوزن نحو خصرك", "اِسْحَبِ الوَزْنَ نَحْوَ خَصْرِكَ"),
        ("اسحبه نحو خصرك", "اِسْحَبْهُ نَحْوَ خَصْرِكَ"),
        ("انحنِ إلى الأمام بظهر مستقيم، والوزن في يدك", "اِنْحَنِ إِلَى الأَمَامِ بِظَهْرٍ مُسْتَقِيمٍ، وَالوَزْنُ فِي يَدِكَ"),
        ("انزل بصدرك نحو الأرض ببطء", "اِنْزِلْ بِصَدْرِكَ نَحْوَ الأَرْضِ بِبُطْءٍ"),
        ("انزل حتى تقترب ركبتك الخلفية من الأرض", "اِنْزِلْ حَتَّى تَقْتَرِبَ رُكْبَتُكَ الخَلْفِيَّةُ مِنَ الأَرْضِ"),
        ("انزل كأنك تجلس على كرسي", "اِنْزِلْ كَأَنَّكَ تَجْلِسُ عَلَى كُرْسِيٍّ"),
        ("تخطو خطوة للأمام وتثني ركبتيك", "تَخْطُو خُطْوَةً لِلْأَمَامِ وَتَثْنِي رُكْبَتَيْكَ"),
        ("تدفع الأرض بيديك وجسمك مستقيم", "تَدْفَعُ الأَرْضَ بِيَدَيْكَ وَجِسْمُكَ مُسْتَقِيمٌ"),
        ("ترفع الوزن فوق رأسك حتى تمتد ذراعاك", "تَرْفَعُ الوَزْنَ فَوْقَ رَأْسِكَ حَتَّى تَمْتَدَّ ذِرَاعَاكَ"),
        ("ترفع الوزن نحو كتفك ومرفقك ثابت", "تَرْفَعُ الوَزْنَ نَحْوَ كَتِفِكَ وَمِرْفَقُكَ ثَابِتٌ"),
        ("تسحب الوزن نحو خصرك وظهرك مستقيم", "تَسْحَبُ الوَزْنَ نَحْوَ خَصْرِكَ وَظَهْرُكَ مُسْتَقِيمٌ"),
        ("تنحني من الورك وظهرك مستقيم، ثم تقف", "تَنْحَنِي مِنَ الوَرِكِ وَظَهْرُكَ مُسْتَقِيمٌ، ثُمَّ تَقِفُ"),
        ("تنزل كأنك تجلس على كرسي، ثم تقف", "تَنْزِلُ كَأَنَّكَ تَجْلِسُ عَلَى كُرْسِيٍّ، ثُمَّ تَقِفُ"),
        ("صدرك مرفوع، وركبتاك باتجاه أصابع قدميك", "صَدْرُكَ مَرْفُوعٌ، وَرُكْبَتَاكَ بِاتِّجَاهِ أَصَابِعِ قَدَمَيْكَ"),
        ("قف والوزن في يديك أمام فخذيك", "قِفْ وَالوَزْنُ فِي يَدَيْكَ أَمَامَ فَخِذَيْكَ"),
        ("قف وقدماك بعرض كتفيك", "قِفْ وَقَدَمَاكَ بِعَرْضِ كَتِفَيْكَ"),
        ("قف ومرفقاك ملاصقان لجسمك", "قِفْ وَمِرْفَقَاكَ مُلَاصِقَانِ لِجِسْمِكَ"),
        ("قف، ثم خذ خطوة كبيرة إلى الأمام", "قِفْ، ثُمَّ خُذْ خُطْوَةً كَبِيرَةً إِلَى الأَمَامِ"),
        ("يداك على الأرض أوسع من كتفيك، وجسمك خط واحد", "يَدَاكَ عَلَى الأَرْضِ أَوْسَعَ مِنْ كَتِفَيْكَ، وَجِسْمُكَ خَطٌّ وَاحِدٌ")
    ]

    /// Longest sentences first, so a short one ("أنزله ببطء") never cuts into a longer one.
    static let voweledByLength = voweled.sorted { $0.written.count > $1.written.count }
}

extension String {
    /// The same sentence ready to be spoken: the exercise sentences with their vowels,
    /// and every exercise name in English. In English nothing changes.
    var spokenNames: String {
        guard Locale.appIsArabic else { return self }
        let voweled = SpokenNames.voweledByLength.reduce(self) { text, sentence in
            text.replacingOccurrences(of: sentence.written, with: sentence.spoken)
        }
        return SpokenNames.english.reduce(voweled) { text, name in
            text.replacingOccurrences(of: name.arabic, with: name.english)
        }
    }

    /// The sentence cut into pieces, each with its language, so the coach says
    /// the English names with an English voice and the rest with the Arabic one.
    var languageRuns: [(text: String, isEnglish: Bool)] {
        var runs: [(text: String, isEnglish: Bool)] = []
        var rest = self[...]
        while let match = rest.firstMatch(of: /[A-Za-z]+(?:[ \-][A-Za-z]+)*/) {
            let before = String(rest[..<match.range.lowerBound])
            if !before.trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters)).isEmpty {
                runs.append((before, false))
            }
            runs.append((String(match.output), true))
            rest = rest[match.range.upperBound...]
        }
        if !rest.trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters)).isEmpty {
            runs.append((String(rest), false))
        }
        return runs
    }
}

extension View {
    /// VoiceOver reads this text with the exercise names in English.
    func spokenLabel(_ text: String) -> some View {
        accessibilityLabel(text.spokenNames)
    }
}
