//
//  AllSetView.swift
//  PULSE
//
//  Onboarding finale. Big AI signature, summary of what's been set, "Open the app".
//

import SwiftUI

struct AllSetView: View {

    var onFinish: () -> Void
    @Environment(User.self) private var user
    @Environment(\.pulseAccent) private var accent

    var body: some View {
        ZStack {
            ZStack {
                PulseColor.bg
                LinearGradient(
                    colors: [accent.color.opacity(0.18), .clear],
                    startPoint: .top, endPoint: .center
                )
            }
            .ignoresSafeArea()

            VStack(spacing: PulseSpacing.xl3) {
                Spacer()
                AISignature(state: .insight, size: 120)
                VStack(spacing: PulseSpacing.s) {
                    MicroLabel("Calibrated", color: accent.color)
                    Text("You're set,\n\(user.name).")
                        .font(.system(size: 36, weight: .semibold))
                        .tracking(-0.7)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(PulseColor.text)
                        .lineSpacing(3)
                }
                summary
                Spacer()
                PrimaryButton(title: "Open PULSE", action: onFinish)
                    .padding(.bottom, PulseSpacing.xl4)
            }
            .padding(.horizontal, PulseSpacing.xl2)
        }
        .navigationBarBackButtonHidden(true)
    }

    private var summary: some View {
        VStack(spacing: PulseSpacing.s) {
            row("Goal", user.goal?.title ?? "—")
            row("Equipment", "\(user.equipment.count) items")
            row("Schedule", "\(user.trainingDaysPerWeek) days / week")
            row("Coach voice", user.coachStyle)
        }
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label.uppercased())
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(0.6)
                .foregroundStyle(PulseColor.text3)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                .foregroundStyle(PulseColor.text)
        }
        .padding(.horizontal, PulseSpacing.l)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(PulseColor.card)
        )
    }
}
