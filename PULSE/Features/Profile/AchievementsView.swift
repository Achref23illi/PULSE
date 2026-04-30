//
//  AchievementsView.swift
//  PULSE
//
//  Badge grid. Locked badges grayscale, unlocked tinted by rarity.
//

import SwiftUI

struct AchievementsView: View {

    @Environment(\.pulseAccent) private var accent
    private var achievements: [Achievement] { MockData.achievements }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl2) {
                summary
                grid
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Achievements")
        .navigationBarTitleDisplayMode(.large)
    }

    private var summary: some View {
        let unlocked = achievements.filter { $0.isUnlocked }.count
        return HStack {
            VStack(alignment: .leading, spacing: 2) {
                MicroLabel("Unlocked")
                Text("\(unlocked) / \(achievements.count)")
                    .font(.system(size: 28, weight: .medium, design: .monospaced))
                    .foregroundStyle(PulseColor.text)
            }
            Spacer()
            ProgressRing(progress: Double(unlocked) / Double(achievements.count), lineWidth: 6) {
                Text("\(Int((Double(unlocked) / Double(achievements.count)) * 100))%")
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(PulseColor.text)
            }
            .frame(width: 56, height: 56)
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var grid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            ForEach(achievements) { a in
                badgeCard(a)
            }
        }
    }

    private func badgeCard(_ a: Achievement) -> some View {
        let tint: Color = {
            switch a.rarity {
            case .legendary: return Color(hex: "#D4FF3A")
            case .rare:      return Color(hex: "#7AF0FF")
            case .common:    return PulseColor.text2
            }
        }()

        return VStack(alignment: .leading, spacing: PulseSpacing.m) {
            ZStack {
                Circle()
                    .fill(a.isUnlocked ? tint.opacity(0.18) : PulseColor.border.opacity(0.3))
                    .frame(width: 56, height: 56)
                Image(systemName: a.isUnlocked ? a.icon : "lock.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(a.isUnlocked ? tint : PulseColor.text3)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(a.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(a.isUnlocked ? PulseColor.text : PulseColor.text2)
                Text(a.detail)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(PulseColor.text3)
                    .lineLimit(2)
            }
        }
        .padding(PulseSpacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(a.isUnlocked ? tint.opacity(0.3) : Color.clear, lineWidth: 1)
        )
        .opacity(a.isUnlocked ? 1 : 0.55)
    }
}

#Preview {
    NavigationStack { AchievementsView() }
        .preferredColorScheme(.dark)
}
