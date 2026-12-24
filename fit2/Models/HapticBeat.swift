import Foundation

/// نبضة اهتزاز واحدة داخل النمط (Model)
enum HapticBeat {
    /// نقرة قصيرة حادة وواضحة
    case tap
    /// نقرة ثقيلة مكتومة، تختلف في إحساسها عن النقرة الحادة
    case thud
    /// اهتزاز طويل
    case long
}
