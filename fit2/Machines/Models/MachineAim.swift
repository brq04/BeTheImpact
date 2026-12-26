import Foundation

/// Where the machine is in the camera frame, and what to tell the user to do about it.
struct MachineAim: Equatable {
    enum Hint: Equatable {
        case turnRight
        case turnLeft
        case moveCloser
        case hold
    }

    /// How far off-centre still counts as centred (a share of the frame width).
    static let centerTolerance = 0.15
    /// The machine has to fill at least this share of the frame.
    static let minArea = 0.15

    /// Negative: machine is to the left. Positive: to the right.
    let offset: Double
    /// Share of the frame the box covers, 0 to 1.
    let area: Double

    init(offset: Double, area: Double) {
        self.offset = offset
        self.area = area
    }

    init(prediction: MachinePrediction, imageWidth: Double, imageHeight: Double) {
        self.init(
            offset: prediction.x / imageWidth - 0.5,
            area: prediction.width * prediction.height / (imageWidth * imageHeight)
        )
    }

    /// 1 when the machine is in the middle. Drives how fast the pulses go.
    var closeness: Double { max(0, 1 - abs(offset) * 2) }

    var isCentered: Bool {
        abs(offset) < Self.centerTolerance && area > Self.minArea
    }

    var hint: Hint {
        if offset >= Self.centerTolerance { return .turnRight }
        if offset <= -Self.centerTolerance { return .turnLeft }
        if area <= Self.minArea { return .moveCloser }
        return .hold
    }
}
