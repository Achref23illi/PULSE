//
//  FriendProfileView.swift
//  PULSE
//

import SwiftUI

struct FriendProfileView: View {

    let friend: Friend
    @Environment(\.pulseAccent) private var accent

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                hero
                stats
                actions
                recent
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var avatar: AppImage {
        switch friend.handle {
        case "@henry":  return .avatarHenry
        case "@tina":   return .avatarTina
        case "@marcus": return .avatarMarcus
        case "@sara":   return .avatarSara
        case "@diego":  return .avatarDiego
        default:        return .avatarSelf
        }
    }

    private var hero: some View {
        HStack(spacing: PulseSpacing.l) {
            CatalogImage(avatar)
                .frame(width: 80, height: 80)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(accent.color.opacity(0.5), lineWidth: 2))

            VStack(alignment: .leading, spacing: 4) {
                Text(friend.name)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(PulseColor.text)
                Text(friend.handle)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(PulseColor.text2)
                if let badge = friend.badge {
                    BadgePill(label: badge, tone: .strength)
                        .padding(.top, 4)
                }
            }
            Spacer()
        }
    }

    private var stats: some View {
        HStack(spacing: PulseSpacing.s) {
            statTile("STREAK", "\(friend.streakDays)", "days")
            statTile("VOLUME", "\(friend.weeklyVolumeKg / 1000)", "tons / wk")
            statTile("DISTANCE", friend.kmAway.map { String(format: "%.1f", $0) } ?? "—", "km away")
        }
    }

    private func statTile(_ label: String, _ value: String, _ sub: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            MicroLabel(label)
            Text(value)
                .font(.system(size: 22, weight: .medium, design: .monospaced))
                .foregroundStyle(PulseColor.text)
            Text(sub)
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(PulseColor.text3)
        }
        .padding(PulseSpacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var actions: some View {
        HStack(spacing: PulseSpacing.s) {
            Button { } label: { Label("Message", systemImage: "bubble.left").frame(maxWidth: .infinity) }
                .buttonStyle(.glass).controlSize(.large).buttonBorderShape(.capsule)
            Button { } label: { Label("Challenge", systemImage: "flag.checkered").frame(maxWidth: .infinity) }
                .buttonStyle(.glassProminent).controlSize(.large).buttonBorderShape(.capsule)
                .tint(accent.color).foregroundStyle(accent.ink)
        }
    }

    private var recent: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Recent activity")
            VStack(spacing: 0) {
                row("Hit 200 kg deadlift", "5h ago")
                Divider().background(PulseColor.border)
                row("12-day training streak", "yesterday")
                Divider().background(PulseColor.border)
                row("Joined the spring strength block", "3d ago")
            }
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(PulseColor.card)
            )
        }
    }

    private func row(_ title: String, _ time: String) -> some View {
        HStack {
            Text(title).font(PulseFont.bodyLarge).foregroundStyle(PulseColor.text)
            Spacer()
            Text(time).font(.system(size: 10, design: .monospaced)).foregroundStyle(PulseColor.text3)
        }
        .padding(.horizontal, PulseSpacing.l).padding(.vertical, 14)
    }
}
