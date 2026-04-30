//
//  RestTimerView.swift
//  PULSE
//
//  Rest-timer ring + numeric. Mirrors the JSX SVG: thin border ring,
//  accent progress arc that brightens past 80% completion.
//

import SwiftUI

struct RestTimerView: View {
    let total: Int
    let remaining: Int
    var onSkip: () -> Void = {}

    @Environment(\.pulseAccent) private var accent

    private var progress: Double {
        guard total > 0 else { return 0 }
        return 1 - Double(remaining) / Double(total)
    }

    private var nearEnd: Bool { progress > 0.8 }

    var body: some View {
        HStack(spacing: PulseSpacing.l) {
            ring
                .frame(width: 80, height: 80)

            VStack(alignment: .leading, spacing: PulseSpacing.xxs) {
                MicroLabel("Rest")
                MonoNumber("\(remaining)s", size: 36, weight: .medium,
                           color: nearEnd ? accent.color : PulseColor.text)
                Text("Coach will cue at 0:00")
                    .font(PulseFont.bodySmall)
                    .foregroundStyle(PulseColor.text2)
            }

            Spacer()

            Button(action: onSkip) {
                MicroLabel("Skip", color: PulseColor.text2)
            }
            .accessibilityLabel("Skip rest")
        }
        .padding(.horizontal, PulseSpacing.xl2)
    }

    private var ring: some View {
        ZStack {
            Circle()
                .stroke(PulseColor.border, lineWidth: 3)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    nearEnd ? accent.color : PulseColor.text2,
                    style: StrokeStyle(lineWidth: 3, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.5), value: progress)
        }
    }
}

#Preview("Rest timer · dark") {
    VStack(spacing: PulseSpacing.l) {
        RestTimerView(total: 90, remaining: 67)
        RestTimerView(total: 90, remaining: 8)
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.dark)
}
