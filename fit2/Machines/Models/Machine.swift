// بيانات أجهزة النادي: ما يشرحه التطبيق لكل جهاز.
import SwiftUI
import Combine
import UIKit
import CoreImage
import CoreText
@preconcurrency import CoreML
@preconcurrency import Vision
@preconcurrency import AVFoundation

struct MachineStep {
    let title: String
    let detail: String
}

struct Machine {
    let name: String
    let summary: String
    let muscles: String
    let seat: String
    let weight: String
    let firstTime: String
    let steps: [MachineStep]

    var spokenGuide: String {
        let spokenSteps = zip([String(localized: "أولا"), String(localized: "ثانيا"), String(localized: "ثالثا")], steps)
            .map { "\($0). \($1.title). \($1.detail)" }
            .joined(separator: " ")
        return String(localized: "\(name). \(summary) يشغل \(muscles). المقعد: \(seat). الوزن: \(weight). أول مرة: \(firstTime). \(spokenSteps)")
    }

    /// Recorded explanation, without extension: "machine_leg_press".
    var voiceFile: String {
        let key = Machine.all.first { $0.value.name == name }?.key ?? ""
        return "machine_" + key.replacingOccurrences(of: " ", with: "_")
    }

    /// اسم الصورة في Assets، مثل machine-leg-press
    var imageName: String {
        let key = Machine.all.first { $0.value.name == name }?.key ?? ""
        return "machine-" + key.replacingOccurrences(of: " ", with: "-")
    }

    private static let pin = String(localized: "مسمار في عمود الأوزان")
    private static let light = String(localized: "ابدأ بأخف وزن")
    private static let handle = String(localized: "تحسس المقبض تحته أو جنبه")

    // المفاتيح الإنجليزية لازم تبقى مثل ما هي في الموديل
    static let all: [String: Machine] = [
        "leg press": Machine(
            name: String(localized: "دفع الرجلين"),
            summary: String(localized: "تدفع لوح الوزن برجولك وأنت قاعد وظهرك مسنود."),
            muscles: String(localized: "الفخذ والأرداف"), seat: handle, weight: String(localized: "مسمار أو أقراص، حسب الجهاز"), firstTime: light,
            steps: [
                MachineStep(title: String(localized: "اقعد وظهرك على المسند"), detail: String(localized: "عدّل المقعد لين تصير ركبك زاوية قائمة.")),
                MachineStep(title: String(localized: "رجولك على اللوح"), detail: String(localized: "بعرض كتوفك، ومشط رجلك كامل على اللوح.")),
                MachineStep(title: String(localized: "ادفع وارجع ببطء"), detail: String(localized: "لا تفرد ركبك على الآخر."))
            ]),
        "leg extension": Machine(
            name: String(localized: "الفخذ الأمامي"),
            summary: String(localized: "ترفع الوسادة بساقك لقدام وأنت قاعد."),
            muscles: String(localized: "الفخذ الأمامي"), seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: String(localized: "اقعد وظهرك على المسند"), detail: String(localized: "ركبك عند حافة المقعد.")),
                MachineStep(title: String(localized: "ساقك ورا الوسادة"), detail: String(localized: "الوسادة فوق كاحلك من قدام، وامسك المقابض اللي جنبك.")),
                MachineStep(title: String(localized: "ارفع ونزّل ببطء"), detail: String(localized: "لا ترمي الوزن ولا تقفل ركبك بقوة."))
            ]),
        "reg curl machine": Machine(
            name: String(localized: "الفخذ الخلفي"),
            summary: String(localized: "تثني ركبك وتسحب الوسادة بكعبك."),
            muscles: String(localized: "الفخذ الخلفي"), seat: String(localized: "قاعد أو منبطح، حسب الجهاز"), weight: pin, firstTime: light,
            steps: [
                MachineStep(title: String(localized: "خذ وضعك"), detail: String(localized: "ركبك على خط محور الجهاز.")),
                MachineStep(title: String(localized: "الوسادة ورا كاحلك"), detail: String(localized: "وامسك المقابض عشان تثبت جسمك.")),
                MachineStep(title: String(localized: "اسحب وارجع ببطء"), detail: String(localized: "حوضك ثابت على المقعد."))
            ]),
        "chest press machine": Machine(
            name: String(localized: "دفع الصدر"),
            summary: String(localized: "تدفع المقابض لقدام وأنت قاعد وظهرك مسنود."),
            muscles: String(localized: "الصدر والترايسبس"), seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: String(localized: "اقعد وظهرك على المسند"), detail: String(localized: "المقابض على مستوى نص صدرك.")),
                MachineStep(title: String(localized: "امسك المقابض"), detail: String(localized: "رسغك مستقيم، ورجولك ثابتة على الأرض.")),
                MachineStep(title: String(localized: "ادفع وارجع ببطء"), detail: String(localized: "لا تقفل كوعك على الآخر."))
            ]),
        "chest fly machine": Machine(
            name: String(localized: "تفتيح الصدر"),
            summary: String(localized: "تضم ذراعينك قدام صدرك وأنت قاعد."),
            muscles: String(localized: "الصدر"), seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: String(localized: "اقعد وظهرك على المسند"), detail: String(localized: "المقابض على مستوى صدرك.")),
                MachineStep(title: String(localized: "امسك المقابض"), detail: String(localized: "كوعك مثني شوي ويبقى كذا.")),
                MachineStep(title: String(localized: "ضم وافتح ببطء"), detail: String(localized: "لا ترجّع يدك ورا كتفك."))
            ]),
        "lat pull down": Machine(
            name: String(localized: "سحب الظهر العلوي"),
            summary: String(localized: "تسحب البار من فوق راسك إلى أعلى صدرك."),
            muscles: String(localized: "الظهر والبايسبس"), seat: String(localized: "ثبّت فخذك تحت الوسادة"), weight: pin, firstTime: light,
            steps: [
                MachineStep(title: String(localized: "تحسس البار فوقك"), detail: String(localized: "ارفع يدك ببطء عشان ما يصدم راسك.")),
                MachineStep(title: String(localized: "امسكه واقعد"), detail: String(localized: "يدينك أوسع من كتوفك شوي، وفخذك تحت الوسادة.")),
                MachineStep(title: String(localized: "اسحب لأعلى صدرك"), detail: String(localized: "وارجعه ببطء، ولا تسحبه ورا رقبتك."))
            ]),
        "seated cable rows": Machine(
            name: String(localized: "سحب الظهر الأرضي"),
            summary: String(localized: "تسحب المقبض لبطنك وأنت قاعد ورجولك قدامك."),
            muscles: String(localized: "الظهر والبايسبس"), seat: String(localized: "مقعد طويل، ورجولك على اللوحين"), weight: pin, firstTime: light,
            steps: [
                MachineStep(title: String(localized: "اقعد ورجولك على اللوحين"), detail: String(localized: "ركبك مثنية شوي.")),
                MachineStep(title: String(localized: "امسك المقبض"), detail: String(localized: "ظهرك مستقيم وصدرك مرفوع.")),
                MachineStep(title: String(localized: "اسحب لبطنك"), detail: String(localized: "وارجعه ببطء بدون ما تقوّس ظهرك."))
            ]),
        "shoulder press machine": Machine(
            name: String(localized: "دفع الأكتاف"),
            summary: String(localized: "تدفع المقابض لفوق وأنت قاعد وظهرك مسنود."),
            muscles: String(localized: "الأكتاف والترايسبس"), seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: String(localized: "اقعد وظهرك على المسند"), detail: String(localized: "المقابض على مستوى كتوفك.")),
                MachineStep(title: String(localized: "امسك المقابض"), detail: String(localized: "رسغك مستقيم.")),
                MachineStep(title: String(localized: "ادفع لفوق وارجع ببطء"), detail: String(localized: "لا تقوّس ظهرك ولا تقفل كوعك."))
            ]),
        "lateral raises machine": Machine(
            name: String(localized: "الرفرفة الجانبية"),
            summary: String(localized: "ترفع ذراعينك للجنب لين مستوى كتوفك."),
            muscles: String(localized: "جوانب الأكتاف"), seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: String(localized: "خذ وضعك"), detail: String(localized: "كتوفك على خط محور الجهاز.")),
                MachineStep(title: String(localized: "ذراعك على الوسادة"), detail: String(localized: "كوعك مثني، ورقبتك مرتاحة.")),
                MachineStep(title: String(localized: "ارفع ونزّل ببطء"), detail: String(localized: "وقف عند مستوى كتفك."))
            ]),
        "arm curl machine": Machine(
            name: String(localized: "البايسبس"),
            summary: String(localized: "تثني كوعك وترفع المقبض وذراعك مسنودة."),
            muscles: String(localized: "البايسبس"), seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: String(localized: "اقعد وذراعك على المسند"), detail: String(localized: "كوعك على خط محور الجهاز.")),
                MachineStep(title: String(localized: "امسك المقابض"), detail: String(localized: "كفك لفوق ورسغك مستقيم.")),
                MachineStep(title: String(localized: "ارفع ونزّل ببطء"), detail: String(localized: "لا تفرد كوعك بقوة."))
            ]),
        "seated dip machine": Machine(
            name: String(localized: "الترايسبس"),
            summary: String(localized: "تدفع المقابض لتحت وأنت قاعد."),
            muscles: String(localized: "الترايسبس والصدر"), seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: String(localized: "اقعد وظهرك على المسند"), detail: String(localized: "إذا فيه حزام أو وسادة للفخذ، ثبّتها.")),
                MachineStep(title: String(localized: "امسك المقابض"), detail: String(localized: "كوعك قريب من جسمك.")),
                MachineStep(title: String(localized: "ادفع لتحت وارجع ببطء"), detail: String(localized: "لا ترفع كتوفك."))
            ]),
        "chinning dipping": Machine(
            name: String(localized: "العقلة والمتوازي"),
            summary: String(localized: "ترفع جسمك بذراعينك على مقابض ثابتة."),
            muscles: String(localized: "الظهر والصدر والذراعين"), seat: String(localized: "بدون مقعد"), weight: String(localized: "وزن جسمك"),
            firstTime: String(localized: "خل أحد معك"),
            steps: [
                MachineStep(title: String(localized: "تحسس المقابض والدرجات"), detail: String(localized: "اعرف مكانها قبل ما تطلع.")),
                MachineStep(title: String(localized: "امسك وثبّت نفسك"), detail: String(localized: "تأكد إن قبضتك قوية قبل ما ترفع رجولك.")),
                MachineStep(title: String(localized: "ارفع وانزل ببطء"), detail: String(localized: "لا تنط وأنت نازل."))
            ]),
        "smith machine": Machine(
            name: String(localized: "جهاز سميث"),
            summary: String(localized: "بار يمشي على سكة ثابتة فوق وتحت."),
            muscles: String(localized: "حسب التمرين"), seat: String(localized: "بدون مقعد ثابت"), weight: String(localized: "أقراص على طرفي البار"),
            firstTime: String(localized: "البار لحاله، وأحد معك"),
            steps: [
                MachineStep(title: String(localized: "تحسس البار والأقراص"), detail: String(localized: "تأكد إن الوزن متساوي في الطرفين.")),
                MachineStep(title: String(localized: "تأكد من قفل الأمان"), detail: String(localized: "خل أحد يضبط لك ارتفاعه قبل ما تبدأ.")),
                MachineStep(title: String(localized: "لف البار عشان ينفك"), detail: String(localized: "وإذا خلصت لفه بالعكس لين يعلق بالخطاف."))
            ])
    ]
}
