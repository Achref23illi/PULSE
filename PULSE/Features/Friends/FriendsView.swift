//
//  FriendsView.swift
//  PULSE
//
//  Leaderboard + nearby. Editorial, not gamified.
//

import SwiftUI

struct FriendsView: View {

    @Environment(\.pulseAccent) private var accent
    private var friends: [Friend] { MockData.friends }

    private var leaderboard: [Friend] {
        friends.sorted { $0.weeklyVolumeKg > $1.weeklyVolumeKg }
    }
    private var nearby: [Friend] {
        friends.compactMap { $0.kmAway != nil ? $0 : nil }
            .sorted { ($0.kmAway ?? 99) < ($1.kmAway ?? 99) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                yourRank
                nearbySection
                leaderboardSection
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Friends")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { } label: {
                    Image(systemName: "person.badge.plus")
                        .font(.system(size: 14, weight: .semibold))
                }
                .buttonStyle(.glass)
                .controlSize(.small)
                .buttonBorderShape(.circle)
            }
        }
    }

    // MARK: Sections

    private var yourRank: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.l) {
            HStack {
                MicroLabel("Your week")
                Spacer()
                Text("vs friends")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(PulseColor.text3)
            }
            HStack(alignment: .lastTextBaseline) {
                Text("3")
                    .font(.system(size: 64, weight: .medium, design: .monospaced))
                    .tracking(-2)
                    .foregroundStyle(accent.color)
                VStack(alignment: .leading, spacing: 4) {
                    Text("of \(friends.count + 1)")
                        .font(.system(size: 14, design: .monospaced))
                        .foregroundStyle(PulseColor.text2)
                    Text("31.0t · ↑ 12.4%")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(PulseColor.text3)
                }
                Spacer()
                AISignature(state: .idle, size: 32)
            }
        }
        .padding(PulseSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var nearbySection: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            HStack {
                MicroLabel("Nearby")
                Spacer()
                Text("Within 5km")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(PulseColor.text3)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: PulseSpacing.s) {
                    ForEach(nearby) { friend in
                        nearbyCard(friend: friend)
                    }
                }
            }
        }
    }

    private func nearbyCard(friend: Friend) -> some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            HStack {
                Text(friend.badge ?? "PULSE+")
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .tracking(0.5)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(accent.color.opacity(0.2), in: Capsule())
                    .foregroundStyle(accent.color)
                Spacer()
                if let km = friend.kmAway {
                    Text(String(format: "%.1f km", km))
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(PulseColor.text3)
                }
            }

            VStack(spacing: PulseSpacing.s) {
                CatalogImage(avatarFor(friend))
                    .frame(width: 84, height: 84)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(accent.color.opacity(0.4), lineWidth: 2))

                VStack(spacing: 2) {
                    Text(friend.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(PulseColor.text)
                    Text(friend.handle)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(PulseColor.text3)
                }
            }
            .frame(maxWidth: .infinity)

            Button("Add friend") { }
                .buttonStyle(.glassProminent)
                .controlSize(.regular)
                .buttonBorderShape(.capsule)
                .tint(accent.color)
                .foregroundStyle(accent.ink)
                .frame(maxWidth: .infinity)
        }
        .padding(PulseSpacing.l)
        .frame(width: 240)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(PulseColor.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(accent.color.opacity(0.25), lineWidth: 1)
        )
    }

    private var leaderboardSection: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("This week's leaderboard")
            VStack(spacing: 0) {
                ForEach(Array(leaderboard.enumerated()), id: \.element.id) { idx, friend in
                    leaderboardRow(rank: idx + 1, friend: friend)
                    if idx < leaderboard.count - 1 {
                        Divider().background(PulseColor.border)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(PulseColor.card)
            )
        }
    }

    private func avatarFor(_ friend: Friend) -> AppImage {
        switch friend.handle {
        case "@henry":  return .avatarHenry
        case "@tina":   return .avatarTina
        case "@marcus": return .avatarMarcus
        case "@sara":   return .avatarSara
        case "@diego":  return .avatarDiego
        default:        return .avatarSelf
        }
    }

    private func leaderboardRow(rank: Int, friend: Friend) -> some View {
        HStack(spacing: PulseSpacing.l) {
            Text(String(format: "%02d", rank))
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundStyle(PulseColor.text3)
                .frame(width: 24, alignment: .leading)

            CatalogImage(avatarFor(friend))
                .frame(width: 36, height: 36)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 1) {
                Text(friend.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(PulseColor.text)
                Text("\(friend.streakDays) day streak")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(PulseColor.text3)
            }
            Spacer()
            Text("\(friend.weeklyVolumeKg / 1000)t")
                .font(.system(size: 14, weight: .semibold, design: .monospaced))
                .foregroundStyle(rank == 1 ? accent.color : PulseColor.text)
        }
        .padding(.horizontal, PulseSpacing.l)
        .padding(.vertical, PulseSpacing.m)
    }
}

#Preview {
    NavigationStack { FriendsView() }
        .preferredColorScheme(.dark)
}
