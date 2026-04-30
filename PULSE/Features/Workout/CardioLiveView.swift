//
//  CardioLiveView.swift
//  PULSE
//
//  Live run / cardio session. Hero photo background, big km counter,
//  pace + heart rate strip, glass control deck.
//

import SwiftUI

struct CardioLiveView: View {

    var onClose: () -> Void = {}

    @Environment(\.pulseAccent) private var accent
    @State private var elapsed: Int = 0
    @State private var distanceKm: Double = 0
    @State private var pace: String = "0:00"
    @State private var hr: Int = 138
    @State private var paused: Bool = false

    var body: some View {
        ZStack {
            CatalogImage(.liveWorkoutRun)
                .ignoresSafeArea()
            LinearGradient(
                colors: [.black.opacity(0.5), .black.opacity(0.1), .black.opacity(0.85)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack {
                topBar
                    .padding(.horizontal, PulseSpacing.xl2)
                    .padding(.top, PulseSpacing.s)
                Spacer()
                center
                Spacer()
                controls
                    .padding(.horizontal, PulseSpacing.l)
                    .padding(.bottom, PulseSpacing.xl4)
            }
        }
        .preferredColorScheme(.dark)
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                if !paused {
                    elapsed += 1
                    distanceKm += 0.0035 + Double.random(in: -0.0008...0.0012)
                    pace = paceFormat(elapsed: elapsed, km: distanceKm)
                    hr = max(110, min(178, hr + Int.random(in: -3...4)))
                }
            }
        }
    }

    private var topBar: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
            }
            .buttonStyle(.glass)
            .controlSize(.small)
            .buttonBorderShape(.circle)

            Spacer()

            HStack(spacing: PulseSpacing.s) {
                AISignature(state: paused ? .idle : .listening, size: 18)
                Text(paused ? "PAUSED" : "RUNNING")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(0.7)
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 12).padding(.vertical, 7)
            .glassEffect(.regular, in: .capsule)

            Spacer()

            Button { } label: {
                Image(systemName: "music.note")
                    .font(.system(size: 14, weight: .semibold))
            }
            .buttonStyle(.glass)
            .controlSize(.small)
            .buttonBorderShape(.circle)
        }
    }

    private var center: some View {
        VStack(spacing: PulseSpacing.s) {
            Text("KILOMETERS")
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .tracking(2)
                .foregroundStyle(.white.opacity(0.6))
            Text(String(format: "%.2f", distanceKm))
                .font(.system(size: 96, weight: .medium, design: .monospaced))
                .tracking(-2.5)
                .foregroundStyle(.white)

            HStack(spacing: PulseSpacing.l) {
                stat(label: "TIME", value: timeFormat(elapsed))
                stat(label: "PACE", value: pace + "/km")
                stat(label: "HR", value: "\(hr) bpm")
            }
        }
    }

    private func stat(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .tracking(0.7)
                .foregroundStyle(.white.opacity(0.5))
            Text(value)
                .font(.system(size: 16, weight: .medium, design: .monospaced))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .glassEffect(.regular, in: .capsule)
    }

    private var controls: some View {
        HStack(spacing: PulseSpacing.s) {
            FloatingActionButton(icon: "lock.fill", size: 56) { }

            Button {
                paused.toggle()
                Haptics.play(.selection)
            } label: {
                HStack {
                    Image(systemName: paused ? "play.fill" : "pause.fill")
                    Text(paused ? "Resume" : "Pause")
                        .font(.system(size: 16, weight: .semibold))
                }
                .frame(maxWidth: .infinity, minHeight: 56)
            }
            .buttonStyle(.glassProminent)
            .buttonBorderShape(.capsule)
            .tint(accent.color)
            .foregroundStyle(accent.ink)

            FloatingActionButton(icon: "stop.fill", size: 56, tint: PulseColor.error, prominent: true) {
                onClose()
            }
        }
    }

    private func timeFormat(_ s: Int) -> String {
        String(format: "%d:%02d", s / 60, s % 60)
    }

    private func paceFormat(elapsed: Int, km: Double) -> String {
        guard km > 0 else { return "0:00" }
        let secPerKm = Double(elapsed) / km
        let m = Int(secPerKm) / 60
        let s = Int(secPerKm) % 60
        return String(format: "%d:%02d", m, s)
    }
}
