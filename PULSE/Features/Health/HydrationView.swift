//
//  HydrationView.swift
//  PULSE
//
//  Water tracker. Tap glasses to log. Goal 3L = 12 glasses.
//

import SwiftUI

struct HydrationView: View {

    @Environment(\.pulseAccent) private var accent
    @State private var glasses: Int = 7
    private let goal = 12

    var body: some View {
        ScrollView {
            VStack(spacing: PulseSpacing.xl3) {
                hero
                glassGrid
                actions
                history
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Hydration")
        .navigationBarTitleDisplayMode(.large)
    }

    private var hero: some View {
        VStack(spacing: PulseSpacing.m) {
            ProgressRing(progress: Double(glasses) / Double(goal), lineWidth: 14) {
                VStack(spacing: 2) {
                    Text(String(format: "%.1fL", Double(glasses) * 0.25))
                        .font(.system(size: 36, weight: .medium, design: .monospaced))
                        .foregroundStyle(PulseColor.text)
                    Text("of \(Int(Double(goal) * 0.25))L")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(PulseColor.text3)
                }
            }
            .frame(width: 200, height: 200)

            Text(glasses >= goal ? "Goal hit. Salt your water." : "\(goal - glasses) glasses to go")
                .font(.system(size: 13, design: .monospaced))
                .foregroundStyle(PulseColor.text2)
        }
        .padding(PulseSpacing.l)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var glassGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 50, maximum: 60), spacing: 8)], spacing: 8) {
            ForEach(0..<goal, id: \.self) { i in
                let filled = i < glasses
                Button {
                    Haptics.play(.selection)
                    glasses = filled ? i : i + 1
                } label: {
                    Image(systemName: filled ? "cup.and.saucer.fill" : "cup.and.saucer")
                        .font(.system(size: 22, weight: .regular))
                        .foregroundStyle(filled ? accent.color : PulseColor.text3)
                        .frame(width: 56, height: 56)
                }
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(PulseColor.card)
                )
            }
        }
    }

    private var actions: some View {
        HStack(spacing: PulseSpacing.s) {
            Button { glasses = max(0, glasses - 1) } label: {
                Label("Remove", systemImage: "minus").frame(maxWidth: .infinity)
            }
            .buttonStyle(.glass)
            .controlSize(.large)
            .buttonBorderShape(.capsule)
            Button { glasses = min(goal, glasses + 1); Haptics.play(.logSet) } label: {
                Label("Add glass", systemImage: "plus").frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.large)
            .buttonBorderShape(.capsule)
            .tint(accent.color)
            .foregroundStyle(accent.ink)
        }
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Last 7 days")
            HStack(spacing: 4) {
                ForEach(0..<7) { i in
                    let value = [10, 12, 8, 11, 9, 12, glasses][i]
                    VStack(spacing: 4) {
                        Capsule()
                            .fill(value >= goal ? accent.color : PulseColor.text3.opacity(0.5))
                            .frame(width: 8, height: CGFloat(value) * 8)
                        Text(["M","T","W","T","F","S","S"][i])
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(PulseColor.text3)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 120, alignment: .bottom)
        }
        .padding(PulseSpacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }
}
