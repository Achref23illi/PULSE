//
//  CoachPersonalityView.swift
//  PULSE
//
//  Pick coach voice. 4 styles, each with a sample sentence.
//

import SwiftUI

struct CoachPersonalityView: View {

    var onContinue: () -> Void
    @Environment(User.self) private var user
    @Environment(\.pulseAccent) private var accent

    private let styles: [(name: String, tagline: String, sample: String)] = [
        ("Direct", "What I'd say in person.", "Skip the deadlift. HRV's down 14ms. Trap-bar at 70% instead."),
        ("Encouraging", "Steady, supportive.", "You've got 8 in you today — slow on the eccentric, breathe."),
        ("Technical", "Coach-speak.", "Eccentric tempo 3010. RPE cap 8. Lock the lats before the pull."),
        ("Minimal", "Just the numbers.", "82.5 × 8. RPE 7. 90s rest."),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                    header
                    list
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
            AISignature(state: .speaking, size: 36)
            Text("How should\nthe coach talk?")
                .font(.system(size: 32, weight: .semibold))
                .tracking(-0.6)
                .foregroundStyle(PulseColor.text)
                .lineSpacing(2)
            Text("You can change this anytime.")
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text2)
        }
    }

    private var list: some View {
        VStack(spacing: PulseSpacing.s) {
            ForEach(styles, id: \.name) { s in
                row(name: s.name, tagline: s.tagline, sample: s.sample)
            }
        }
    }

    private func row(name: String, tagline: String, sample: String) -> some View {
        let active = user.coachStyle == name
        return Button {
            Haptics.play(.selection)
            user.coachStyle = name
        } label: {
            VStack(alignment: .leading, spacing: PulseSpacing.s) {
                HStack {
                    Text(name)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(PulseColor.text)
                    Text("·")
                        .foregroundStyle(PulseColor.text3)
                    Text(tagline)
                        .font(PulseFont.bodySmall)
                        .foregroundStyle(PulseColor.text2)
                    Spacer()
                    if active {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(accent.color)
                    }
                }
                Text("\u{201C}\(sample)\u{201D}")
                    .font(.system(size: 14, weight: .regular, design: .default))
                    .italic()
                    .foregroundStyle(active ? PulseColor.text : PulseColor.text2)
                    .lineSpacing(2)
            }
            .padding(PulseSpacing.l)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(PulseColor.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(active ? accent.color : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var footer: some View {
        PrimaryButton(title: "Continue", action: onContinue)
    }
}
