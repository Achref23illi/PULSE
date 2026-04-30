//
//  WeeklyReviewView.swift
//  PULSE
//
//  Sunday's editorial recap. Long-form prose + key stats grid + chart.
//

import SwiftUI
import Charts

struct WeeklyReviewView: View {

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                masthead
                hero
                statsGrid
                bodyText
                signoff
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { } label: { Image(systemName: "square.and.arrow.up") }
                    .buttonStyle(.glass).controlSize(.small).buttonBorderShape(.circle)
            }
        }
    }

    private var masthead: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            HStack {
                Text("PULSE WEEKLY")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(accent.color)
                Spacer()
                Text("VOL · 18 · APR 24 — 30")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(PulseColor.text3)
            }
            Rectangle().fill(PulseColor.border).frame(height: 1)
        }
    }

    private var hero: some View {
        Text("A patient week —\nbuilt by sleep,\nspent on the floor.")
            .font(.system(size: 36, weight: .semibold))
            .tracking(-0.6)
            .foregroundStyle(PulseColor.text)
            .lineSpacing(2)
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            tile("VOLUME", "31.0t", "↗ +12.4%")
            tile("SESSIONS", "5", "of 4 planned")
            tile("AVG RPE", "7.2", "↓ 0.4")
            tile("PRS", "2", "Bench, 5K")
        }
    }

    private func tile(_ label: String, _ value: String, _ sub: String) -> some View {
        VStack(alignment: .leading, spacing: PulseSpacing.xs) {
            MicroLabel(label)
            Text(value)
                .font(.system(size: 32, weight: .medium, design: .monospaced))
                .foregroundStyle(PulseColor.text)
            Text(sub)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(PulseColor.text2)
        }
        .padding(PulseSpacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var bodyText: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.l) {
            Text("Volume climbed 12.4% over the four-week average without RPE following — that's adaptation, not strain. The two PRs landed in windows where readiness was above 75; that pattern is real and you should keep stacking heavy work into those days.")
                .font(.system(size: 16))
                .foregroundStyle(PulseColor.text)
                .lineSpacing(4)
            Text("Sleep is the variable holding you back. You averaged 6.4 hours; another hour would put you in the top quartile of your training year. Tuesday's missed lift was 92% sleep-debt, 8% loading.")
                .font(.system(size: 16))
                .foregroundStyle(PulseColor.text)
                .lineSpacing(4)
            Text("Plan for next week: push the hinge work earlier, protect Wednesday for recovery, schedule the long run for Saturday morning when fatigue is lowest.")
                .font(.system(size: 16))
                .foregroundStyle(PulseColor.text)
                .lineSpacing(4)
        }
    }

    private var signoff: some View {
        HStack(spacing: PulseSpacing.s) {
            AISignature(state: .idle, size: 18)
            Text("PULSE · 30 APR")
                .font(.system(size: 11, design: .monospaced))
                .tracking(0.5)
                .foregroundStyle(PulseColor.text2)
            Spacer()
        }
    }
}
