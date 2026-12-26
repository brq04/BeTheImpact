import Foundation

/// Every machine we can explain. The keys must stay exactly as the model names its classes.
enum MachineCatalog {
    private static let pin = "مسمار في عمود الأوزان"
    private static let light = "ابدأ بأخف وزن"
    private static let handle = "تحسس المقبض تحته أو جنبه"

    static let all: [Machine] = [
        Machine(
            key: "leg press",
            name: "دفع الرجلين",
            summary: "تدفع لوح الوزن برجولك وأنت قاعد وظهرك مسنود.",
            muscles: "الفخذ والأرداف", seat: handle, weight: "مسمار أو أقراص، حسب الجهاز", firstTime: light,
            steps: [
                MachineStep(title: "اقعد وظهرك على المسند", detail: "عدّل المقعد لين تصير ركبك زاوية قائمة."),
                MachineStep(title: "رجولك على اللوح", detail: "بعرض كتوفك، ومشط رجلك كامل على اللوح."),
                MachineStep(title: "ادفع وارجع ببطء", detail: "لا تفرد ركبك على الآخر.")
            ]),
        Machine(
            key: "leg extension",
            name: "الفخذ الأمامي",
            summary: "ترفع الوسادة بساقك لقدام وأنت قاعد.",
            muscles: "الفخذ الأمامي", seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "اقعد وظهرك على المسند", detail: "ركبك عند حافة المقعد."),
                MachineStep(title: "ساقك ورا الوسادة", detail: "الوسادة فوق كاحلك من قدام، وامسك المقابض اللي جنبك."),
                MachineStep(title: "ارفع ونزّل ببطء", detail: "لا ترمي الوزن ولا تقفل ركبك بقوة.")
            ]),
        Machine(
            key: "reg curl machine",
            name: "الفخذ الخلفي",
            summary: "تثني ركبك وتسحب الوسادة بكعبك.",
            muscles: "الفخذ الخلفي", seat: "قاعد أو منبطح، حسب الجهاز", weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "خذ وضعك", detail: "ركبك على خط محور الجهاز."),
                MachineStep(title: "الوسادة ورا كاحلك", detail: "وامسك المقابض عشان تثبت جسمك."),
                MachineStep(title: "اسحب وارجع ببطء", detail: "حوضك ثابت على المقعد.")
            ]),
        Machine(
            key: "chest press machine",
            name: "دفع الصدر",
            summary: "تدفع المقابض لقدام وأنت قاعد وظهرك مسنود.",
            muscles: "الصدر والترايسبس", seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "اقعد وظهرك على المسند", detail: "المقابض على مستوى نص صدرك."),
                MachineStep(title: "امسك المقابض", detail: "رسغك مستقيم، ورجولك ثابتة على الأرض."),
                MachineStep(title: "ادفع وارجع ببطء", detail: "لا تقفل كوعك على الآخر.")
            ]),
        Machine(
            key: "chest fly machine",
            name: "تفتيح الصدر",
            summary: "تضم ذراعينك قدام صدرك وأنت قاعد.",
            muscles: "الصدر", seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "اقعد وظهرك على المسند", detail: "المقابض على مستوى صدرك."),
                MachineStep(title: "امسك المقابض", detail: "كوعك مثني شوي ويبقى كذا."),
                MachineStep(title: "ضم وافتح ببطء", detail: "لا ترجّع يدك ورا كتفك.")
            ]),
        Machine(
            key: "lat pull down",
            name: "سحب الظهر العلوي",
            summary: "تسحب البار من فوق راسك إلى أعلى صدرك.",
            muscles: "الظهر والبايسبس", seat: "ثبّت فخذك تحت الوسادة", weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "تحسس البار فوقك", detail: "ارفع يدك ببطء عشان ما يصدم راسك."),
                MachineStep(title: "امسكه واقعد", detail: "يدينك أوسع من كتوفك شوي، وفخذك تحت الوسادة."),
                MachineStep(title: "اسحب لأعلى صدرك", detail: "وارجعه ببطء، ولا تسحبه ورا رقبتك.")
            ]),
        Machine(
            key: "seated cable rows",
            name: "سحب الظهر الأرضي",
            summary: "تسحب المقبض لبطنك وأنت قاعد ورجولك قدامك.",
            muscles: "الظهر والبايسبس", seat: "مقعد طويل، ورجولك على اللوحين", weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "اقعد ورجولك على اللوحين", detail: "ركبك مثنية شوي."),
                MachineStep(title: "امسك المقبض", detail: "ظهرك مستقيم وصدرك مرفوع."),
                MachineStep(title: "اسحب لبطنك", detail: "وارجعه ببطء بدون ما تقوّس ظهرك.")
            ]),
        Machine(
            key: "shoulder press machine",
            name: "دفع الأكتاف",
            summary: "تدفع المقابض لفوق وأنت قاعد وظهرك مسنود.",
            muscles: "الأكتاف والترايسبس", seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "اقعد وظهرك على المسند", detail: "المقابض على مستوى كتوفك."),
                MachineStep(title: "امسك المقابض", detail: "رسغك مستقيم."),
                MachineStep(title: "ادفع لفوق وارجع ببطء", detail: "لا تقوّس ظهرك ولا تقفل كوعك.")
            ]),
        Machine(
            key: "lateral raises machine",
            name: "الرفرفة الجانبية",
            summary: "ترفع ذراعينك للجنب لين مستوى كتوفك.",
            muscles: "جوانب الأكتاف", seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "خذ وضعك", detail: "كتوفك على خط محور الجهاز."),
                MachineStep(title: "ذراعك على الوسادة", detail: "كوعك مثني، ورقبتك مرتاحة."),
                MachineStep(title: "ارفع ونزّل ببطء", detail: "وقف عند مستوى كتفك.")
            ]),
        Machine(
            key: "arm curl machine",
            name: "البايسبس",
            summary: "تثني كوعك وترفع المقبض وذراعك مسنودة.",
            muscles: "البايسبس", seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "اقعد وذراعك على المسند", detail: "كوعك على خط محور الجهاز."),
                MachineStep(title: "امسك المقابض", detail: "كفك لفوق ورسغك مستقيم."),
                MachineStep(title: "ارفع ونزّل ببطء", detail: "لا تفرد كوعك بقوة.")
            ]),
        Machine(
            key: "seated dip machine",
            name: "الترايسبس",
            summary: "تدفع المقابض لتحت وأنت قاعد.",
            muscles: "الترايسبس والصدر", seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "اقعد وظهرك على المسند", detail: "إذا فيه حزام أو وسادة للفخذ، ثبّتها."),
                MachineStep(title: "امسك المقابض", detail: "كوعك قريب من جسمك."),
                MachineStep(title: "ادفع لتحت وارجع ببطء", detail: "لا ترفع كتوفك.")
            ]),
        Machine(
            key: "chinning dipping",
            name: "العقلة والمتوازي",
            summary: "ترفع جسمك بذراعينك على مقابض ثابتة.",
            muscles: "الظهر والصدر والذراعين", seat: "بدون مقعد", weight: "وزن جسمك",
            firstTime: "خل أحد معك",
            steps: [
                MachineStep(title: "تحسس المقابض والدرجات", detail: "اعرف مكانها قبل ما تطلع."),
                MachineStep(title: "امسك وثبّت نفسك", detail: "تأكد إن قبضتك قوية قبل ما ترفع رجولك."),
                MachineStep(title: "ارفع وانزل ببطء", detail: "لا تنط وأنت نازل.")
            ]),
        Machine(
            key: "smith machine",
            name: "جهاز سميث",
            summary: "بار يمشي على سكة ثابتة فوق وتحت.",
            muscles: "حسب التمرين", seat: "بدون مقعد ثابت", weight: "أقراص على طرفي البار",
            firstTime: "البار لحاله، وأحد معك",
            steps: [
                MachineStep(title: "تحسس البار والأقراص", detail: "تأكد إن الوزن متساوي في الطرفين."),
                MachineStep(title: "تأكد من قفل الأمان", detail: "خل أحد يضبط لك ارتفاعه قبل ما تبدأ."),
                MachineStep(title: "لف البار عشان ينفك", detail: "وإذا خلصت لفه بالعكس لين يعلق بالخطاف.")
            ])
    ]

    private static let byKey: [String: Machine] =
        Dictionary(uniqueKeysWithValues: all.map { ($0.key, $0) })

    /// Finds a machine by the class name the model returned (case does not matter).
    static func machine(forModelClass name: String) -> Machine? {
        byKey[name.lowercased()]
    }
}
