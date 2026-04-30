//
//  ReferralView.swift
//  PULSE
//

import SwiftUI

struct ReferralView: View {

    @Environment(\.pulseAccent) private var accent
    @State private var copied = false
    private let code = "ACHRAF-PULSE"

    var body: some View {
        ScrollView {
            VStack(spacing: PulseSpacing.xl3) {
                hero
                codeCard
                howItWorks
                actions
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Refer a friend")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var hero: some View {
        VStack(spacing: PulseSpacing.s) {
            AISignature(state: .insight, size: 80)
            Text("Bring someone\nyou'd train with.")
                .font(.system(size: 30, weight: .semibold))
                .tracking(-0.5)
                .multilineTextAlignment(.center)
                .foregroundStyle(PulseColor.text)
            Text("They get a free month. So do you.")
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text2)
                .multilineTextAlignment(.center)
        }
    }

    private var codeCard: some View {
        VStack(spacing: PulseSpacing.s) {
            MicroLabel("Your invite code")
            HStack(spacing: PulseSpacing.s) {
                Text(code)
                    .font(.system(size: 24, weight: .semibold, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(accent.color)
                Button {
                    UIPasteboard.general.string = code
                    Haptics.play(.selection)
                    copied = true
                    Task { try? await Task.sleep(for: .seconds(2)); copied = false }
                } label: {
                    Image(systemName: copied ? "checkmark" : "doc.on.doc")
                        .font(.system(size: 14, weight: .semibold))
                }
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .controlSize(.regular)
                .foregroundStyle(PulseColor.text)
            }
        }
        .padding(PulseSpacing.xl)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var howItWorks: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.l) {
            MicroLabel("How it works")
            step("01", "Share your code or link.")
            step("02", "They sign up and start training.")
            step("03", "You both get a month of PULSE+.")
        }
    }

    private func step(_ n: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: PulseSpacing.m) {
            Text(n)
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundStyle(accent.color)
                .frame(width: 24, alignment: .leading)
            Text(text)
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text)
        }
    }

    private var actions: some View {
        VStack(spacing: PulseSpacing.s) {
            PrimaryButton(title: "Share invite") { }
            GhostButton(title: "Copy link") {
                UIPasteboard.general.string = "https://pulse.app/i/\(code)"
            }
        }
    }
}
