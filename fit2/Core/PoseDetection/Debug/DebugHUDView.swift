//
//  DebugHUDView.swift
//  Developer overlay: FPS, old analyzers (squat/curl) and the generic engine state.
//

import SwiftUI

struct DebugHUDView: View {
    @ObservedObject var camera: PoseCamera

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(String(format: "FPS %.1f | %.1f ms", camera.fps, camera.latencyMs))
                .foregroundColor(.white)
            Text("\(camera.exercise.rawValue) | camera: \(ExerciseLibrary.definition(for: camera.exercise).view.rawValue) view")
                .foregroundColor(.white).bold()

            oldAnalyzer
            engine

            if let w = camera.warning {
                Text("WARNING: \(w)").foregroundColor(.red).bold()
            }
        }
        .font(.footnote)
        .padding(8)
        .background(.black.opacity(0.5))
        .padding(.horizontal, 8)
        .padding(.top, 60)   // keeps the stats below the clock/notch
    }

    /// Existing analyzers (squat and curl only)
    @ViewBuilder
    private var oldAnalyzer: some View {
        switch camera.exercise {
        case .squat:
            Text("OLD  Reps: \(camera.squat.reps) | \(camera.squat.phase.rawValue)")
                .foregroundColor(.white).bold()
            if let k = camera.squat.kneeAngle {
                Text(String(format: "Knee %.0f°", k)).foregroundColor(.white)
            }
            if let m = camera.squat.message {
                Text(m).foregroundColor(.yellow)
            }
        case .curl:
            Text("OLD  Reps: \(camera.curl.reps) | \(camera.curl.phase.rawValue)")
                .foregroundColor(.white).bold()
            if let e = camera.curl.elbowAngle {
                Text(String(format: "Elbow %.0f°", e)).foregroundColor(.white)
            }
            if let m = camera.curl.message {
                Text(m).foregroundColor(.yellow)
            }
        default:
            EmptyView()
        }
    }

    /// Generic engine (all exercises)
    @ViewBuilder
    private var engine: some View {
        Text("ENGINE  Reps: \(camera.engine.reps) | \(camera.engine.phase.rawValue)")
            .foregroundColor(.cyan).bold()
        Text(camera.engine.side).foregroundColor(.cyan)
        if let s = camera.engine.signal {
            Text(String(format: "Signal %.0f°", s)).foregroundColor(.cyan)
        }
        ForEach(camera.engine.measurements.sorted(by: { $0.key < $1.key }), id: \.key) { item in
            Text(String(format: "%@ %.0f°", item.key, item.value)).foregroundColor(.cyan)
        }
        if let m = camera.engine.message {
            Text(m).foregroundColor(.orange)
        }
    }
}
