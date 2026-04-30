//
//  HealthKitConnectView.swift
//  PULSE
//
//  Asks for HealthKit / Whoop / Garmin / Strava connections.
//

import SwiftUI

struct HealthKitConnectView: View {

    var onContinue: () -> Void
    @Environment(\.pulseAccent) private var accent
    @State private var connected: Set<String> = ["Apple Health"]

    private let providers: [(name: String, icon: String, tint: Color)] = [
        ("Apple Health", "heart.fill", Color(hex: "#FF4D6E")),
        ("Whoop", "waveform", Color(hex: "#7AF0FF")),
        ("Garmin", "figure.run", Color(hex: "#2BC0FF")),
        ("Strava", "figure.outdoor.cycle", Color(hex: "#FFB347")),
        ("Oura", "circle.dashed", Color(hex: "#A8E6A1")),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                    header
                    providersList
                }
                .padding(.horizontal, PulseSpacing.xl2)
                .padding(.top, PulseSpacing.xl3)
            }
            footer
                .padding(.horizontal, PulseSpacing.xl2)
                .padding(.bottom, PulseSpacing.xl4)
        }
        .background(PulseColor.bg)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel("Step · Health")
            Text("Plug in what you already wear.")
                .font(.system(size: 30, weight: .semibold))
                .tracking(-0.5)
                .foregroundStyle(PulseColor.text)
            Text("We read sleep, HRV, heart rate. The coach uses them to set today's load.")
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text2)
                .lineSpacing(2)
        }
    }

    private var providersList: some View {
        VStack(spacing: PulseSpacing.s) {
            ForEach(providers, id: \.name) { p in
                row(p.name, p.icon, p.tint)
            }
        }
    }

    private func row(_ name: String, _ icon: String, _ tint: Color) -> some View {
        let isConnected = connected.contains(name)
        return HStack(spacing: PulseSpacing.l) {
            ZStack {
                Circle().fill(tint.opacity(0.18))
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(tint)
            }
            .frame(width: 36, height: 36)
            Text(name)
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text)
            Spacer()
            if isConnected {
                Text("CONNECTED")
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .tracking(0.5)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(accent.color.opacity(0.18), in: Capsule())
                    .foregroundStyle(accent.color)
            } else {
                Button("Connect") {
                    Haptics.play(.selection)
                    connected.insert(name)
                }
                .buttonStyle(.glass)
                .controlSize(.small)
                .buttonBorderShape(.capsule)
                .foregroundStyle(PulseColor.text)
            }
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var footer: some View {
        VStack(spacing: PulseSpacing.s) {
            PrimaryButton(title: "Continue", action: onContinue)
            GhostButton(title: "Skip", action: onContinue)
        }
    }
}
