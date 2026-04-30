//
//  AIVoiceView.swift
//  PULSE
//
//  Full-screen voice surface. A single living orb in the center whose mesh
//  gradient drifts continuously while the AI is "speaking". Mic + close
//  controls anchor the bottom bar.
//

import SwiftUI

struct AIVoiceView: View {

    var onClose: () -> Void = {}

    @Environment(\.pulseAccent) private var accent
    @State private var phase: Double = 0
    @State private var listening: Bool = true

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            backgroundGlow
                .ignoresSafeArea()

            VStack(spacing: PulseSpacing.l) {
                topBar
                    .padding(.horizontal, PulseSpacing.xl2)
                    .padding(.top, PulseSpacing.s)

                Spacer()

                AIVoiceOrb(phase: phase, listening: listening, accent: accent.color)
                    .frame(width: 260, height: 260)

                Spacer()

                bottomBar
                    .padding(.horizontal, PulseSpacing.xl2)
                    .padding(.bottom, PulseSpacing.xl2)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            withAnimation(.linear(duration: 12).repeatForever(autoreverses: false)) {
                phase = 1
            }
        }
    }

    private var topBar: some View {
        HStack(spacing: 6) {
            Text("PULSE")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
            Text("Voice")
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(.white.opacity(0.55))
            Spacer()
        }
    }

    private var bottomBar: some View {
        HStack(spacing: PulseSpacing.l) {
            Spacer()

            Button {
                Haptics.play(.selection)
                withAnimation(PulseMotion.standard) { listening.toggle() }
            } label: {
                Image(systemName: listening ? "mic.fill" : "mic.slash.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().strokeBorder(.white.opacity(0.12), lineWidth: 1))
            }
            .accessibilityLabel(listening ? "Mute" : "Unmute")

            Button {
                Haptics.play(.logSet)
                onClose()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(width: 56, height: 56)
                    .background(Color.white, in: Circle())
            }
            .accessibilityLabel("Close")

            Spacer()
        }
    }

    private var backgroundGlow: some View {
        RadialGradient(
            colors: [accent.color.opacity(0.18), .black.opacity(0)],
            center: .center,
            startRadius: 30,
            endRadius: 360
        )
    }
}

// MARK: - Orb

struct AIVoiceOrb: View {
    var phase: Double
    var listening: Bool
    var accent: Color

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0/60.0)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let pulse = (sin(t * (listening ? 2.4 : 1.0)) + 1) / 2  // 0...1
            ZStack {
                // soft outer halo, breathes with the listening state
                Circle()
                    .fill(accent.opacity(0.18))
                    .blur(radius: 40)
                    .scaleEffect(1.0 + pulse * 0.08)

                // shifting mesh sphere
                MeshOrb(t: t, accent: accent)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .strokeBorder(.white.opacity(0.06), lineWidth: 1)
                    )
                    .shadow(color: accent.opacity(0.35), radius: 30, y: 6)
                    .scaleEffect(1.0 + pulse * 0.025)
            }
            .accessibilityLabel(listening ? "Listening" : "Muted")
        }
    }
}

private struct MeshOrb: View {
    var t: Double
    var accent: Color

    var body: some View {
        if #available(iOS 18.0, *) {
            let p = drift(t: t)
            MeshGradient(
                width: 3,
                height: 3,
                points: [
                    // Edge stops are LOCKED so the mesh boundary stays a clean
                    // rectangle and the clipped Circle keeps a perfect outline.
                    .init(0.0, 0.0),
                    .init(0.5, 0.0),
                    .init(1.0, 0.0),
                    .init(0.0, 0.5),
                    // Only the center stop drifts — that's what makes the
                    // gradient appear to "breathe" inside the circle.
                    .init(Float(0.5 + p.0 * 0.18), Float(0.5 + p.1 * 0.18)),
                    .init(1.0, 0.5),
                    .init(0.0, 1.0),
                    .init(0.5, 1.0),
                    .init(1.0, 1.0),
                ],
                colors: palette(t: t)
            )
        } else {
            AngularGradient(
                colors: palette(t: t),
                center: .center,
                angle: .degrees(t * 30)
            )
        }
    }

    private func drift(t: Double) -> (Float, Float, Float, Float) {
        (
            Float(sin(t * 0.7)),
            Float(cos(t * 0.5 + 1.0)),
            Float(sin(t * 0.4 + 2.0)),
            Float(cos(t * 0.6 + 3.0))
        )
    }

    private func palette(t: Double) -> [Color] {
        // Three accent tones drift through the 9 mesh stops over time.
        let a = accent
        let cool = Color(hex: "#7AF0FF")
        let warm = Color(hex: "#FF6BD6")
        let deep = Color(hex: "#3B5BFF")
        let ink  = Color(hex: "#0A0A0B")

        let s1 = (sin(t * 0.4) + 1) / 2
        let s2 = (sin(t * 0.6 + 1.2) + 1) / 2
        let s3 = (sin(t * 0.5 + 2.4) + 1) / 2

        return [
            mix(a, cool, s1),
            mix(cool, warm, s2),
            mix(warm, a, s3),

            mix(deep, a, s2),
            mix(cool, warm, s1),
            mix(a, deep, s3),

            mix(ink, deep, 0.6),
            mix(deep, warm, s1),
            mix(ink, a, 0.5),
        ]
    }

    private func mix(_ a: Color, _ b: Color, _ t: Double) -> Color {
        let ua = UIColor(a)
        let ub = UIColor(b)
        var ar: CGFloat = 0, ag: CGFloat = 0, ab: CGFloat = 0, aa: CGFloat = 0
        var br: CGFloat = 0, bg: CGFloat = 0, bb: CGFloat = 0, ba: CGFloat = 0
        ua.getRed(&ar, green: &ag, blue: &ab, alpha: &aa)
        ub.getRed(&br, green: &bg, blue: &bb, alpha: &ba)
        let k = CGFloat(max(0, min(1, t)))
        return Color(
            red: Double(ar + (br - ar) * k),
            green: Double(ag + (bg - ag) * k),
            blue: Double(ab + (bb - ab) * k),
            opacity: Double(aa + (ba - aa) * k)
        )
    }
}

#Preview {
    AIVoiceView()
        .preferredColorScheme(.dark)
}
