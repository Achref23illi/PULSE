//
//  ChallengesView.swift
//  PULSE
//

import SwiftUI

struct ChallengesView: View {

    @Environment(\.pulseAccent) private var accent

    private struct Challenge: Identifiable {
        let id = UUID()
        let title: String
        let detail: String
        let progress: Double
        let participants: Int
        let endsIn: String
        let mood: PhotoMood
    }

    private let active: [Challenge] = [
        .init(title: "5K Sub-21", detail: "Run a 5K under 21 minutes.", progress: 0.78, participants: 124, endsIn: "ends in 6d", mood: .stride),
        .init(title: "31 Days, 31 Sessions", detail: "Train every day this month.", progress: 0.51, participants: 412, endsIn: "ends in 16d", mood: .iron),
    ]
    private let suggested: [Challenge] = [
        .init(title: "Bodyweight squat 100", detail: "Squat your bodyweight × 5 unbroken.", progress: 0, participants: 38, endsIn: "no end date", mood: .iron),
        .init(title: "10K Streak", detail: "10,000 steps daily for 14 days.", progress: 0, participants: 188, endsIn: "no end date", mood: .stride),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                section(title: "Active", items: active, isActive: true)
                section(title: "Suggested for you", items: suggested, isActive: false)
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Challenges")
        .navigationBarTitleDisplayMode(.large)
    }

    private func section(title: String, items: [Challenge], isActive: Bool) -> some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel(title)
            VStack(spacing: PulseSpacing.s) {
                ForEach(items) { ch in
                    card(ch, isActive: isActive)
                }
            }
        }
    }

    private func card(_ c: Challenge, isActive: Bool) -> some View {
        ZStack(alignment: .bottomLeading) {
            PhotoPlaceholder(mood: c.mood) { Color.clear }
            LinearGradient(colors: [.black.opacity(0), .black.opacity(0.75)], startPoint: .top, endPoint: .bottom)
            VStack(alignment: .leading, spacing: PulseSpacing.s) {
                Spacer()
                Text(c.title)
                    .font(.system(size: 22, weight: .semibold))
                    .tracking(-0.4)
                    .foregroundStyle(.white)
                Text(c.detail)
                    .font(PulseFont.bodySmall)
                    .foregroundStyle(.white.opacity(0.8))
                    .lineLimit(2)
                if isActive {
                    HStack {
                        Capsule().fill(accent.color)
                            .frame(width: 80 * CGFloat(c.progress), height: 4)
                        Capsule().fill(.white.opacity(0.2))
                            .frame(height: 4)
                    }
                    .frame(height: 4)
                    .clipped()
                }
                HStack {
                    Text("\(c.participants) athletes")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.7))
                    Spacer()
                    Text(c.endsIn.uppercased())
                        .font(.system(size: 9, weight: .semibold, design: .monospaced))
                        .tracking(0.5)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(.ultraThinMaterial, in: Capsule())
                        .foregroundStyle(.white)
                }
            }
            .padding(PulseSpacing.l)
        }
        .frame(height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}
