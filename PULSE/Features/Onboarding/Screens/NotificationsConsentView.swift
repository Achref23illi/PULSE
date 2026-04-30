//
//  NotificationsConsentView.swift
//  PULSE
//
//  Single-pane notifications opt-in.
//

import SwiftUI
import UserNotifications

struct NotificationsConsentView: View {

    var onContinue: () -> Void
    @Environment(User.self) private var user
    @Environment(\.pulseAccent) private var accent
    @State private var requesting = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                    header
                    examples
                }
                .padding(.horizontal, PulseSpacing.xl2)
                .padding(.top, PulseSpacing.xl3)
            }
            footer
                .padding(.horizontal, PulseSpacing.xl2)
                .padding(.bottom, PulseSpacing.xl4)
        }
        .background(PulseColor.bg)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            AISignature(state: .insight, size: 40)
            Text("We're not\nchatty.")
                .font(.system(size: 32, weight: .semibold))
                .tracking(-0.6)
                .foregroundStyle(PulseColor.text)
                .lineSpacing(2)
            Text("Three notification kinds. That's it.")
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text2)
        }
    }

    private var examples: some View {
        VStack(spacing: PulseSpacing.s) {
            example(title: "Pre-session prep",
                    body: "30 min before your session. Says what's planned and why.",
                    time: "8:30 AM")
            example(title: "PR landed",
                    body: "Only when you actually beat one.",
                    time: "Just now")
            example(title: "Weekly review",
                    body: "Sunday morning. A short editorial of your week.",
                    time: "Sunday")
        }
    }

    private func example(title: String, body: String, time: String) -> some View {
        HStack(alignment: .top, spacing: PulseSpacing.l) {
            ZStack {
                Circle().fill(accent.color)
                AISignature(state: .idle, size: 18, color: accent.ink)
            }
            .frame(width: 32, height: 32)
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text("PULSE")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(PulseColor.text)
                    Spacer()
                    Text(time)
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(PulseColor.text3)
                }
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(PulseColor.text)
                Text(body)
                    .font(PulseFont.bodySmall)
                    .foregroundStyle(PulseColor.text2)
                    .lineSpacing(2)
            }
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var footer: some View {
        VStack(spacing: PulseSpacing.s) {
            PrimaryButton(title: requesting ? "Requesting…" : "Allow notifications", isLoading: requesting) {
                Task {
                    requesting = true
                    let center = UNUserNotificationCenter.current()
                    let granted = (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
                    user.hasGrantedNotifications = granted
                    requesting = false
                    onContinue()
                }
            }
            GhostButton(title: "Maybe later", action: onContinue)
        }
    }
}
