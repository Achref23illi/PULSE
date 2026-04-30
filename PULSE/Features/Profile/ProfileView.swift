//
//  ProfileView.swift
//  PULSE
//
//  You / profile. Identity card → quick actions → stats grid → settings list.
//

import SwiftUI

struct ProfileView: View {

    @Environment(User.self) private var user
    @Environment(\.pulseAccent) private var accent

    var onAchievements: () -> Void = {}
    var onFriends: () -> Void = {}
    var onNotifications: () -> Void = {}
    var onPaywall: () -> Void = {}

    private let rows: [(title: String, detail: String?, icon: String, route: AppRoute)] = [
        ("Streak",                "47 days",                       "flame.fill",              .streak),
        ("Refer a friend",        "Both get a free month",         "gift.fill",               .referral),
        ("Settings",              nil,                              "gearshape.fill",          .settings),
        ("Goals & training plan", "Strength",                       "target",                  .goals),
        ("Health & integrations", "Apple Health, Whoop",            "heart.text.square.fill",  .settings),
        ("Privacy",               nil,                              "lock.fill",               .settings),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: PulseSpacing.l) {
                identity
                quickActions
                stats
                membership
                settingsList
                signOut
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("You")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: Sections

    private var identity: some View {
        HStack(spacing: PulseSpacing.l) {
            CatalogImage(.avatarSelf)
                .frame(width: 64, height: 64)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(accent.color.opacity(0.4), lineWidth: 2))

            VStack(alignment: .leading, spacing: 2) {
                Text(user.name.isEmpty ? "Athlete" : user.name)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(PulseColor.text)
                HStack(spacing: PulseSpacing.s) {
                    MonoNumber("47", size: 14, color: accent.color)
                    Text("DAY STREAK")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .tracking(0.6)
                        .foregroundStyle(PulseColor.text2)
                }
            }
            Spacer()
            Button(action: onNotifications) {
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 14, weight: .semibold))
            }
            .buttonStyle(.glass)
            .controlSize(.regular)
            .buttonBorderShape(.circle)
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var quickActions: some View {
        HStack(spacing: PulseSpacing.s) {
            quickAction(icon: "trophy.fill", label: "Achievements", action: onAchievements)
            quickAction(icon: "person.2.fill", label: "Friends", action: onFriends)
            quickAction(icon: "bell.fill", label: "Inbox", action: onNotifications)
        }
    }

    private func quickAction(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: PulseSpacing.s) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(accent.color)
                Text(label.uppercased())
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .tracking(0.6)
                    .foregroundStyle(PulseColor.text2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, PulseSpacing.l)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(PulseColor.card)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var stats: some View {
        HStack(spacing: PulseSpacing.s) {
            statCell(label: "WORKOUTS", value: "184")
            statCell(label: "VOLUME", value: "412t")
            statCell(label: "PRS", value: "23")
        }
    }

    private func statCell(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            MonoNumber(value, size: 22, weight: .medium)
            Text(label)
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .tracking(0.6)
                .foregroundStyle(PulseColor.text2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var membership: some View {
        Button(action: onPaywall) {
            HStack(spacing: PulseSpacing.l) {
                ZStack {
                    Circle().fill(accent.color)
                        .frame(width: 38, height: 38)
                    AISignature(state: .idle, size: 24, color: accent.ink)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("PULSE+")
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .tracking(1.5)
                        .foregroundStyle(accent.color)
                    Text("Active · $30/mo")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(PulseColor.text2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(PulseColor.text3)
            }
            .padding(PulseSpacing.l)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(PulseColor.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(accent.color.opacity(0.25), lineWidth: 1)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var settingsList: some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.element.title) { idx, row in
                NavigationLink(value: row.route) {
                HStack(spacing: PulseSpacing.l) {
                    Image(systemName: row.icon)
                        .font(.system(size: 13))
                        .foregroundStyle(PulseColor.text2)
                        .frame(width: 22)
                    Text(row.title)
                        .font(PulseFont.bodyLarge)
                        .foregroundStyle(PulseColor.text)
                    Spacer()
                    if let d = row.detail {
                        Text(d)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundStyle(PulseColor.text2)
                    }
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(PulseColor.text3)
                }
                .padding(.horizontal, PulseSpacing.l)
                .padding(.vertical, 14)
                }
                .buttonStyle(.plain)
                if idx < rows.count - 1 {
                    Divider().background(PulseColor.border)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var signOut: some View {
        Button("Sign out") { user.signOut() }
            .buttonStyle(.glass)
            .controlSize(.large)
            .buttonBorderShape(.capsule)
            .tint(PulseColor.error)
            .foregroundStyle(PulseColor.error)
            .frame(maxWidth: .infinity)
    }
}

#Preview {
    NavigationStack {
        ProfileView()
            .environment(User())
    }
    .preferredColorScheme(.dark)
}
