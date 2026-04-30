//
//  WorkoutWatchView.swift
//  PULSE Watch App
//
//  Single-screen watch surface: current set, heart rate, AI signature.
//  Reads from a shared App Group + WatchConnectivity in a later phase.
//

import SwiftUI
import HealthKit

struct WorkoutWatchView: View {

    @State private var heartRate: Int = 148
    @State private var setLabel: String = "SET 3 / 4"
    @State private var weight: Double = 82.5
    @State private var reps: Int = 8
    @State private var rest: Int = 42

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text(setLabel)
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(0.7)
                    .foregroundStyle(PulseAccent.volt.color)
                Spacer()
                AISignature(state: .idle, size: 14)
            }
            Spacer()
            VStack(spacing: 2) {
                Text(formatWeight(weight))
                    .font(.system(size: 44, weight: .medium, design: .monospaced))
                    .tracking(-1)
                    .foregroundStyle(.white)
                Text("KG · \(reps) REPS")
                    .font(.system(size: 10, design: .monospaced))
                    .tracking(0.7)
                    .foregroundStyle(Color(hex: "#9B9BA3"))
            }
            Spacer()
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text("\(heartRate)")
                        .font(.system(size: 18, weight: .medium, design: .monospaced))
                        .foregroundStyle(.white)
                    Text("BPM")
                        .font(.system(size: 8, design: .monospaced))
                        .tracking(0.8)
                        .foregroundStyle(Color(hex: "#9B9BA3"))
                }
                Spacer()
                Text("0:\(String(format: "%02d", rest))")
                    .font(.system(size: 14, design: .monospaced))
                    .foregroundStyle(PulseAccent.volt.color)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 10)
    }

    private func formatWeight(_ kg: Double) -> String {
        kg.truncatingRemainder(dividingBy: 1) == 0
            ? String(format: "%.0f", kg)
            : String(format: "%.1f", kg)
    }
}

#Preview {
    WorkoutWatchView()
}
