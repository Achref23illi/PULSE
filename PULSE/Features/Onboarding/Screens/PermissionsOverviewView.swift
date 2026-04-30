//
//  PermissionsOverviewView.swift
//  PULSE
//
//  Pre-permissions explainer. Lists what we'll ask for and why.
//

import SwiftUI

struct PermissionsOverviewView: View {

    var onContinue: () -> Void
    @Environment(\.pulseAccent) private var accent

    private let items: [(icon: String, title: String, body: String)] = [
        ("heart.fill",
         "Apple Health",
         "Reads heart rate, sleep, HRV, and active minutes. Writes workouts back."),
        ("mic.fill",
         "Microphone",
         "So the coach can hear you mid-set without you touching the phone."),
        ("camera.fill",
         "Camera",
         "Frame analysis on your reps. Nothing leaves the device."),
        ("bell.fill",
         "Notifications",
         "Pre-session prep, post-session debrief, weekly reviews. We're not chatty."),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                    header
                    list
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
            AISignature(state: .idle, size: 36)
            Text("Four small\npermissions.")
                .font(.system(size: 32, weight: .semibold))
                .tracking(-0.6)
                .foregroundStyle(PulseColor.text)
            Text("Each one unlocks a part of the coach. You can change any of them later in Settings.")
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text2)
                .lineSpacing(2)
        }
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.l) {
            ForEach(items.indices, id: \.self) { i in
                let item = items[i]
                HStack(alignment: .top, spacing: PulseSpacing.l) {
                    ZStack {
                        Circle().fill(accent.color.opacity(0.18))
                        Image(systemName: item.icon)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(accent.color)
                    }
                    .frame(width: 36, height: 36)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.title)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(PulseColor.text)
                        Text(item.body)
                            .font(PulseFont.bodySmall)
                            .foregroundStyle(PulseColor.text2)
                            .lineSpacing(2)
                    }
                }
            }
        }
    }

    private var footer: some View {
        VStack(spacing: PulseSpacing.s) {
            PrimaryButton(title: "Continue", action: onContinue)
            GhostButton(title: "Skip for now", action: onContinue)
        }
    }
}
