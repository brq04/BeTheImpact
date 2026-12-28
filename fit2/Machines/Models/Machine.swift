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
        let spokenSteps = zip(["أولا", "ثانيا", "ثالثا"], steps)
            .map { "\($0). \($1.title). \($1.detail)" }
            .joined(separator: " ")
        return "\(name). \(summary) يشغل \(muscles). المقعد: \(seat). الوزن: \(weight). أول مرة: \(firstTime). \(spokenSteps)"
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

    private static let pin = "مسمار في عمود الأوزان"
    private static let light = "ابدأ بأخف وزن"
    private static let handle = "تحسس المقبض تحته أو جنبه"

    // المفاتيح الإنجليزية لازم تبقى مثل ما هي في الموديل
    static let all: [String: Machine] = [
        "leg press": Machine(
            name: "دفع الرجلين",
            summary: "تدفع لوح الوزن برجولك وأنت قاعد وظهرك مسنود.",
            muscles: "الفخذ والأرداف", seat: handle, weight: "مسمار أو أقراص، حسب الجهاز", firstTime: light,
            steps: [
                MachineStep(title: "اقعد وظهرك على المسند", detail: "عدّل المقعد لين تصير ركبك زاوية قائمة."),
                MachineStep(title: "رجولك على اللوح", detail: "بعرض كتوفك، ومشط رجلك كامل على اللوح."),
                MachineStep(title: "ادفع وارجع ببطء", detail: "لا تفرد ركبك على الآخر.")
            ]),
        "leg extension": Machine(
            name: "الفخذ الأمامي",
            summary: "ترفع الوسادة بساقك لقدام وأنت قاعد.",
            muscles: "الفخذ الأمامي", seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "اقعد وظهرك على المسند", detail: "ركبك عند حافة المقعد."),
                MachineStep(title: "ساقك ورا الوسادة", detail: "الوسادة فوق كاحلك من قدام، وامسك المقابض اللي جنبك."),
                MachineStep(title: "ارفع ونزّل ببطء", detail: "لا ترمي الوزن ولا تقفل ركبك بقوة.")
            ]),
        "reg curl machine": Machine(
            name: "الفخذ الخلفي",
            summary: "تثني ركبك وتسحب الوسادة بكعبك.",
            muscles: "الفخذ الخلفي", seat: "قاعد أو منبطح، حسب الجهاز", weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "خذ وضعك", detail: "ركبك على خط محور الجهاز."),
                MachineStep(title: "الوسادة ورا كاحلك", detail: "وامسك المقابض عشان تثبت جسمك."),
                MachineStep(title: "اسحب وارجع ببطء", detail: "حوضك ثابت على المقعد.")
            ]),
        "chest press machine": Machine(
            name: "دفع الصدر",
            summary: "تدفع المقابض لقدام وأنت قاعد وظهرك مسنود.",
            muscles: "الصدر والترايسبس", seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "اقعد وظهرك على المسند", detail: "المقابض على مستوى نص صدرك."),
                MachineStep(title: "امسك المقابض", detail: "رسغك مستقيم، ورجولك ثابتة على الأرض."),
                MachineStep(title: "ادفع وارجع ببطء", detail: "لا تقفل كوعك على الآخر.")
            ]),
        "chest fly machine": Machine(
            name: "تفتيح الصدر",
            summary: "تضم ذراعينك قدام صدرك وأنت قاعد.",
            muscles: "الصدر", seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "اقعد وظهرك على المسند", detail: "المقابض على مستوى صدرك."),
                MachineStep(title: "امسك المقابض", detail: "كوعك مثني شوي ويبقى كذا."),
                MachineStep(title: "ضم وافتح ببطء", detail: "لا ترجّع يدك ورا كتفك.")
            ]),
        "lat pull down": Machine(
            name: "سحب الظهر العلوي",
            summary: "تسحب البار من فوق راسك إلى أعلى صدرك.",
            muscles: "الظهر والبايسبس", seat: "ثبّت فخذك تحت الوسادة", weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "تحسس البار فوقك", detail: "ارفع يدك ببطء عشان ما يصدم راسك."),
                MachineStep(title: "امسكه واقعد", detail: "يدينك أوسع من كتوفك شوي، وفخذك تحت الوسادة."),
                MachineStep(title: "اسحب لأعلى صدرك", detail: "وارجعه ببطء، ولا تسحبه ورا رقبتك.")
            ]),
        "seated cable rows": Machine(
            name: "سحب الظهر الأرضي",
            summary: "تسحب المقبض لبطنك وأنت قاعد ورجولك قدامك.",
            muscles: "الظهر والبايسبس", seat: "مقعد طويل، ورجولك على اللوحين", weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "اقعد ورجولك على اللوحين", detail: "ركبك مثنية شوي."),
                MachineStep(title: "امسك المقبض", detail: "ظهرك مستقيم وصدرك مرفوع."),
                MachineStep(title: "اسحب لبطنك", detail: "وارجعه ببطء بدون ما تقوّس ظهرك.")
            ]),
        "shoulder press machine": Machine(
            name: "دفع الأكتاف",
            summary: "تدفع المقابض لفوق وأنت قاعد وظهرك مسنود.",
            muscles: "الأكتاف والترايسبس", seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "اقعد وظهرك على المسند", detail: "المقابض على مستوى كتوفك."),
                MachineStep(title: "امسك المقابض", detail: "رسغك مستقيم."),
                MachineStep(title: "ادفع لفوق وارجع ببطء", detail: "لا تقوّس ظهرك ولا تقفل كوعك.")
            ]),
        "lateral raises machine": Machine(
            name: "الرفرفة الجانبية",
            summary: "ترفع ذراعينك للجنب لين مستوى كتوفك.",
            muscles: "جوانب الأكتاف", seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "خذ وضعك", detail: "كتوفك على خط محور الجهاز."),
                MachineStep(title: "ذراعك على الوسادة", detail: "كوعك مثني، ورقبتك مرتاحة."),
                MachineStep(title: "ارفع ونزّل ببطء", detail: "وقف عند مستوى كتفك.")
            ]),
        "arm curl machine": Machine(
            name: "البايسبس",
            summary: "تثني كوعك وترفع المقبض وذراعك مسنودة.",
            muscles: "البايسبس", seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "اقعد وذراعك على المسند", detail: "كوعك على خط محور الجهاز."),
                MachineStep(title: "امسك المقابض", detail: "كفك لفوق ورسغك مستقيم."),
                MachineStep(title: "ارفع ونزّل ببطء", detail: "لا تفرد كوعك بقوة.")
            ]),
        "seated dip machine": Machine(
            name: "الترايسبس",
            summary: "تدفع المقابض لتحت وأنت قاعد.",
            muscles: "الترايسبس والصدر", seat: handle, weight: pin, firstTime: light,
            steps: [
                MachineStep(title: "اقعد وظهرك على المسند", detail: "إذا فيه حزام أو وسادة للفخذ، ثبّتها."),
                MachineStep(title: "امسك المقابض", detail: "كوعك قريب من جسمك."),
                MachineStep(title: "ادفع لتحت وارجع ببطء", detail: "لا ترفع كتوفك.")
            ]),
        "chinning dipping": Machine(
            name: "العقلة والمتوازي",
            summary: "ترفع جسمك بذراعينك على مقابض ثابتة.",
            muscles: "الظهر والصدر والذراعين", seat: "بدون مقعد", weight: "وزن جسمك",
            firstTime: "خل أحد معك",
            steps: [
                MachineStep(title: "تحسس المقابض والدرجات", detail: "اعرف مكانها قبل ما تطلع."),
                MachineStep(title: "امسك وثبّت نفسك", detail: "تأكد إن قبضتك قوية قبل ما ترفع رجولك."),
                MachineStep(title: "ارفع وانزل ببطء", detail: "لا تنط وأنت نازل.")
            ]),
        "smith machine": Machine(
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
}
