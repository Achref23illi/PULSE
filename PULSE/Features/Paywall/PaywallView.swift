//
//  PaywallView.swift
//  PULSE
//
//  PULSE+ subscription. Single tier, monthly/annual toggle.
//

import SwiftUI

struct PaywallView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.pulseAccent) private var accent
    @State private var annual: Bool = true

    private let benefits: [(String, String)] = [
        ("Adaptive coach", "Daily plans that adjust to your sleep, HRV, and last session."),
        ("Voice + form analysis", "Hands-free coaching during sets. Real-time form review on every rep."),
        ("Editorial weekly review", "Magazine-quality writeups of how you're actually progressing."),
        ("Apple Health, Whoop, Garmin", "We read everything you already track and turn it into prescription."),
        ("Watch + Live Activity", "Set, rest timer, heart rate on your wrist and Dynamic Island."),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: PulseSpacing.xl3) {
                hero
                tiers
                benefitsList
                cta
                footer
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.xl4)
            .padding(.bottom, 120)
        }
        .background(
            ZStack {
                PulseColor.bg
                LinearGradient(
                    colors: [accent.color.opacity(0.18), .clear],
                    startPoint: .top, endPoint: .center
                )
            }
            .ignoresSafeArea()
        )
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                }
                .buttonStyle(.glass)
                .controlSize(.small)
                .buttonBorderShape(.circle)
            }
        }
    }

    private var hero: some View {
        VStack(spacing: PulseSpacing.l) {
            AISignature(state: .insight, size: 80)
            VStack(spacing: PulseSpacing.s) {
                Text("PULSE+")
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(accent.color)
                Text("A coach that's\npaying attention.")
                    .font(.system(size: 32, weight: .semibold))
                    .tracking(-0.6)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(PulseColor.text)
                    .lineSpacing(3)
            }
        }
    }

    private var tiers: some View {
        VStack(spacing: PulseSpacing.s) {
            tierRow(label: "Annual", price: "$240/yr",  per: "$20/mo", isSelected: annual, savings: "Save 33%") {
                annual = true
            }
            tierRow(label: "Monthly", price: "$30/mo", per: "Cancel anytime", isSelected: !annual, savings: nil) {
                annual = false
            }
        }
    }

    private func tierRow(label: String, price: String, per: String, isSelected: Bool, savings: String?, onTap: @escaping () -> Void) -> some View {
        Button(action: onTap) {
            HStack(spacing: PulseSpacing.l) {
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
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text(label)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(PulseColor.text)
                        if let savings {
                            Text(savings.uppercased())
                                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                                .tracking(0.5)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(accent.color, in: Capsule())
                                .foregroundStyle(accent.ink)
                        }
                    }
                    Text(per)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(PulseColor.text2)
                }
                Spacer()
                Text(price)
                    .font(.system(size: 17, weight: .semibold, design: .monospaced))
                    .foregroundStyle(PulseColor.text)
            }
            .padding(PulseSpacing.l)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(PulseColor.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(isSelected ? accent.color : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var benefitsList: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.l) {
            MicroLabel("What you get")
            VStack(alignment: .leading, spacing: PulseSpacing.l) {
                ForEach(Array(benefits.enumerated()), id: \.offset) { _, b in
                    HStack(alignment: .top, spacing: PulseSpacing.m) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(accent.color)
                            .padding(.top, 2)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(b.0)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(PulseColor.text)
                            Text(b.1)
                                .font(PulseFont.bodySmall)
                                .foregroundStyle(PulseColor.text2)
                                .lineSpacing(2)
                        }
                    }
                }
            }
        }
    }

    private var cta: some View {
        VStack(spacing: PulseSpacing.s) {
            PrimaryButton(title: annual ? "Start · $240/yr" : "Start · $30/mo") {
                dismiss()
            }
            Text("7-day free trial · cancel anytime")
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(PulseColor.text3)
        }
    }

    private var footer: some View {
        HStack(spacing: 16) {
            Button("Restore") { }
            Text("·")
            Button("Terms") { }
            Text("·")
            Button("Privacy") { }
        }
        .font(.system(size: 11, design: .monospaced))
        .foregroundStyle(PulseColor.text3)
    }
}

#Preview {
    NavigationStack { PaywallView() }
        .preferredColorScheme(.dark)
}
