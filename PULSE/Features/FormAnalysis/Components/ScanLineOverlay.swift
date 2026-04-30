//
//  ScanLineOverlay.swift
//  PULSE
//
//  Animated horizontal scan line in accent. Travels from 25% → 75% of the
//  frame on a 3s loop with a soft glow. Visual intent matches the JSX
//  `pulseScan` keyframes — the glow is approximated with a vertically
//  blurred rect since SwiftUI lacks `box-shadow` inset glows.
//

import SwiftUI

struct ScanLineOverlay: View {
    @Environment(\.pulseAccent) private var accent

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { context in
            GeometryReader { proxy in
                let t = context.date.timeIntervalSinceReferenceDate
                let phase = (t.truncatingRemainder(dividingBy: 3) / 3) // 0…1
                let y = proxy.size.height * (0.25 + 0.5 * phase)
                let alpha = max(0, min(1, sin(phase * .pi) * 1.4))

                ZStack(alignment: .topLeading) {
                    Rectangle()
                        .fill(accent.color.opacity(0.15 * alpha))
                        .frame(height: 18)
                        .blur(radius: 6)
                        .offset(y: y - 9)
                    Rectangle()
                        .fill(accent.color.opacity(0.7 * alpha))
                        .frame(height: 1)
                        .offset(y: y)
                }
            }
        }
        .allowsHitTesting(false)
    }
}
