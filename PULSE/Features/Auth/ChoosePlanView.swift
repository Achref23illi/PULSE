//
//  ChoosePlanView.swift
//  PULSE
//
//  Plan selection step inside the sign-up flow. Renders annual vs monthly
//  PULSE+ tiers and a free trial option, then continues to email verification.
//

import SwiftUI

enum SignupPlan: String, Hashable {
    case annual, monthly, trial
}

struct ChoosePlanView: View {

    var onContinue: (SignupPlan) -> Void

    @Environment(\.pulseAccent) private var accent
    @State private var pick: SignupPlan = .annual

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                header
                tiers
                perks
                continueButton
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.xl3)
            .padding(.bottom, 120)
        }
        .background(
            ZStack {
                PulseColor.bg
                LinearGradient(
                    colors: [accent.color.opacity(0.16), .clear],
                    startPoint: .top, endPoint: .center
                )
            }
            .ignoresSafeArea()
        )
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel("Step 3 of 3")
            Text("Choose your plan.")
                .font(.system(size: 32, weight: .semibold))
                .tracking(-0.6)
                .foregroundStyle(PulseColor.text)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("Cancel anytime. Adaptive coaching kicks in the moment you sign in.")
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text2)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var tiers: some View {
        VStack(spacing: PulseSpacing.s) {
            tierRow(
                plan: .annual,
                title: "Annual",
                price: "$240/yr",
                per: "$20/mo billed yearly",
                badge: "BEST VALUE · SAVE 33%"
            )
            tierRow(
                plan: .monthly,
                title: "Monthly",
                price: "$30/mo",
                per: "Cancel anytime",
                badge: nil
            )
            tierRow(
                plan: .trial,
                title: "7-day free trial",
                price: "Free",
                per: "Then $30/mo · cancel before day 7",
                badge: nil
            )
        }
    }

    private func tierRow(plan: SignupPlan, title: String, price: String, per: String, badge: String?) -> some View {
        let isSelected = pick == plan
        return Button {
            Haptics.play(.selection)
            withAnimation(PulseMotion.standard) { pick = plan }
        } label: {
            HStack(alignment: .center, spacing: PulseSpacing.l) {
                ZStack {
                    Circle()
                        .strokeBorder(isSelected ? accent.color : PulseColor.border, lineWidth: 2)
                        .frame(width: 22, height: 22)
                    if isSelected {
                        Circle()
                            .fill(accent.color)
                            .frame(width: 12, height: 12)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: PulseSpacing.s) {
                        Text(title)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(PulseColor.text)
                        if let badge {
                            Text(badge)
                                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                                .tracking(0.6)
                                .foregroundStyle(accent.ink)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(accent.color, in: Capsule())
                        }
                    }
                    Text(per)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(PulseColor.text2)
                }

                Spacer()

                Text(price)
                    .font(.system(size: 16, weight: .semibold, design: .monospaced))
                    .foregroundStyle(PulseColor.text)
            }
            .padding(PulseSpacing.l)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(PulseColor.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(isSelected ? accent.color : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var perks: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel("Included with every plan")
            VStack(alignment: .leading, spacing: PulseSpacing.s) {
                perkRow(icon: "waveform.path.ecg", text: "Adaptive plans tuned to sleep, HRV, and recent training load")
                perkRow(icon: "mic.fill",         text: "Hands-free voice coaching during sets")
                perkRow(icon: "applewatch",       text: "Live Activity, watch app, and Dynamic Island support")
                perkRow(icon: "newspaper.fill",   text: "Editorial weekly review of how you actually progressed")
            }
        }
    }

    private func perkRow(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: PulseSpacing.m) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(accent.color)
                .frame(width: 22)
            Text(text)
                .font(.system(size: 13))
                .foregroundStyle(PulseColor.text)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }

    private var continueButton: some View {
        VStack(spacing: PulseSpacing.s) {
            PrimaryButton(title: pick == .trial ? "Start 7-day free trial" : "Continue") {
                onContinue(pick)
            }
            Text("Renews automatically. Manage in App Store settings.")
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(PulseColor.text3)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    ChoosePlanView { _ in }
        .preferredColorScheme(.dark)
}
