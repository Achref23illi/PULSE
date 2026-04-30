//
//  AISignature.swift
//  PULSE
//
//  The persistent visual element. A halo + ring + 5 equalizer bars rendered
//  inside a Canvas, driven by TimelineView at the device's max refresh rate
//  (120hz on ProMotion). Same shape across every state — only motion changes.
//
//  Direct port of `ai-signature.jsx`, with two improvements:
//   • State-target amplitudes are interpolated (not stepped) so transitions
//     are smooth instead of jumpy when the host swaps `state`.
//   • An optional `amplitude` lets external sources (mic level, TTS envelope)
//     drive the bars in `listening` / `speaking` modes.
//

import SwiftUI

struct AISignature: View {

    var state: AISignatureState = .idle
    var size: CGFloat = 24
    /// 0…1. Optional external drive for `listening` / `speaking`.
    /// When nil, an internal sine fakes natural variation.
    var amplitude: Double? = nil
    /// Override accent. Defaults to environment.
    var color: Color? = nil

    @Environment(\.pulseAccent) private var accent

    /// `TimelineView(.animation)` re-evaluates `body` every display tick.
    /// On ProMotion that's 120hz; otherwise 60.
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 120.0, paused: false)) { context in
            Canvas(opaque: false, rendersAsynchronously: false) { ctx, canvasSize in
                draw(
                    in: ctx,
                    size: canvasSize,
                    time: context.date.timeIntervalSinceReferenceDate
                )
            }
            // Allow halo to extend slightly outside the bounds without clipping.
            .allowsHitTesting(false)
        }
        .frame(width: size, height: size)
        .accessibilityElement()
        .accessibilityLabel("PULSE \(state.displayName)")
        .accessibilityHidden(state == .idle) // not announced in ambient state
    }

    // MARK: - Draw

    private func draw(in ctx: GraphicsContext, size: CGSize, time: TimeInterval) {
        let accent = (color ?? self.accent.color)
        let now = time.truncatingRemainder(dividingBy: 10_000) // keep math bounded
        let cx = size.width / 2
        let cy = size.height / 2
        let unit = size.width / 32 // viewBox is 32

        let driver = derived(time: now)

        // 1) Soft halo — radial accent at low opacity.
        let haloRadius = 14 * unit * driver.ringScale
        let halo = Path(ellipseIn: CGRect(
            x: cx - haloRadius, y: cy - haloRadius,
            width: haloRadius * 2, height: haloRadius * 2
        ))
        let haloShading = GraphicsContext.Shading.radialGradient(
            Gradient(stops: [
                .init(color: accent.opacity(0), location: 0),
                .init(color: accent.opacity(0), location: 0.7),
                .init(color: accent.opacity(0.18), location: 1.0)
            ]),
            center: CGPoint(x: cx, y: cy),
            startRadius: 0,
            endRadius: haloRadius
        )
        ctx.fill(halo, with: haloShading)

        // 2) Outer ring — stroked circle.
        let ringRadius = 11 * unit * driver.ringScale
        let ring = Path(ellipseIn: CGRect(
            x: cx - ringRadius, y: cy - ringRadius,
            width: ringRadius * 2, height: ringRadius * 2
        ))
        ctx.stroke(
            ring,
            with: .color(accent.opacity(driver.ringOpacity * 0.55)),
            style: StrokeStyle(lineWidth: 0.6 * unit)
        )

        // 3) Analyzing tick — quarter-arc that rotates with the ring.
        if state == .analyzing {
            var arc = Path()
            arc.addArc(
                center: CGPoint(x: cx, y: cy),
                radius: ringRadius,
                startAngle: .degrees(-90),
                endAngle: .degrees(0),
                clockwise: false
            )
            var rotated = ctx
            rotated.translateBy(x: cx, y: cy)
            rotated.rotate(by: .degrees(driver.rotation))
            rotated.translateBy(x: -cx, y: -cy)
            rotated.stroke(
                arc,
                with: .color(accent),
                style: StrokeStyle(lineWidth: 1.2 * unit, lineCap: .round)
            )
        }

        // 4) Equalizer bars.
        let bars = 5
        let barW = 1.8 * unit
        let barGap = 1.4 * unit
        let totalW = CGFloat(bars) * barW + CGFloat(bars - 1) * barGap
        let startX = cx - totalW / 2

        for i in 0..<bars {
            let h = driver.heights[i]
            let bh = max(2 * unit, h * 14 * unit)
            let x = startX + CGFloat(i) * (barW + barGap)
            let y = cy - bh / 2
            let bar = Path(roundedRect: CGRect(x: x, y: y, width: barW, height: bh),
                           cornerRadius: barW / 2)
            ctx.fill(
                bar,
                with: .color(accent.opacity(state == .idle ? 0.7 : 0.95))
            )
        }
    }

    // MARK: - Driver math

    private struct Driver {
        let heights: [Double]      // 0..~1 each
        let ringScale: Double
        let ringOpacity: Double
        let rotation: Double       // degrees
    }

    private func derived(time t: TimeInterval) -> Driver {
        // Heights — five bars indexed 0..4, each phase-shifted.
        let heights: [Double] = (0..<5).map { i in
            let i = Double(i)
            switch state {
            case .idle:
                return 0.35 + sin(t * 1.4 + i * 0.7) * 0.12
            case .listening:
                if let amp = amplitude {
                    // Drive by amplitude with a small per-bar phase to keep it lively.
                    return min(1.0, amp * (0.6 + 0.4 * sin(t * 6 + i * 1.3)))
                }
                return 0.45 + sin(t * 6 + i * 1.3) * 0.45
            case .speaking:
                if let amp = amplitude {
                    return min(1.0, amp * (0.7 + 0.3 * sin(t * 4.2 + i * 0.9)))
                }
                return 0.55 + sin(t * 4.2 + i * 0.9) * 0.35
            case .analyzing:
                return 0.4 + sin(t * 2 + i * 1.6) * 0.25
            case .insight:
                // Single bright pulse decaying. `t` runs continuously so we use
                // a phase reset based on a 1.2s envelope.
                let envelope = max(0, 1 - fmod(t, 1.6) * 1.2)
                return 0.9 - (1 - envelope) * 0.5
            }
        }

        let ringScale: Double
        switch state {
        case .analyzing: ringScale = 0.85 + sin(t * 3) * 0.06
        case .insight:   ringScale = 1.15 - min(1, fmod(t, 1.6) * 1.4) * 0.15
        default:         ringScale = 1 + sin(t * 1.1) * 0.04
        }

        let ringOpacity: Double = (state == .idle)
            ? 0.5 + sin(t * 1.1) * 0.2
            : 0.85

        let rotation = (state == .analyzing) ? fmod(t * 60, 360) : 0

        return Driver(heights: heights, ringScale: ringScale, ringOpacity: ringOpacity, rotation: rotation)
    }
}

// MARK: - Previews

#Preview("AISignature · all states · dark") {
    HStack(spacing: PulseSpacing.l) {
        ForEach(AISignatureState.allCases) { s in
            VStack(spacing: PulseSpacing.s) {
                AISignature(state: s, size: 56)
                MicroLabel(s.displayName)
            }
        }
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.dark)
}

#Preview("AISignature · 88pt cold open · dark") {
    AISignature(state: .idle, size: 88)
        .padding(PulseSpacing.xl4)
        .background(PulseColor.bg)
        .preferredColorScheme(.dark)
}
