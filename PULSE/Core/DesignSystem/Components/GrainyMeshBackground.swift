//
//  GrainyMeshBackground.swift
//  PULSE
//
//  Editorial mesh-gradient backdrop with a soft grain pass. Use as the
//  background of a screen for an atmospheric, non-flat dark surface.
//

import SwiftUI

struct GrainyMeshBackground: View {

    @Environment(\.pulseAccent) private var accent
    var intensity: Double = 0.55
    /// 0...1 — how strongly the volt accent bleeds into the mesh. 0.18 is the
    /// subtle Home-screen mood; 0.45+ leans into the editorial green wash.
    var accentStrength: Double = 0.18

    var body: some View {
        ZStack {
            PulseColor.bg

            mesh
                .opacity(intensity)
                .blur(radius: 32)

            grain
                .blendMode(.overlay)
                .opacity(0.18)

            LinearGradient(
                colors: [.black.opacity(0.0), .black.opacity(0.35)],
                startPoint: .top, endPoint: .bottom
            )
            .allowsHitTesting(false)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var mesh: some View {
        if #available(iOS 18.0, *) {
            let weak = accent.color.opacity(accentStrength * 0.5)
            let mid  = accent.color.opacity(accentStrength)
            let hot  = accent.color.opacity(min(1, accentStrength * 1.6))
            MeshGradient(
                width: 3, height: 3,
                points: [
                    .init(0.0, 0.0), .init(0.5, 0.0), .init(1.0, 0.0),
                    .init(0.0, 0.5), .init(0.5, 0.5), .init(1.0, 0.5),
                    .init(0.0, 1.0), .init(0.5, 1.0), .init(1.0, 1.0),
                ],
                colors: [
                    Color(hex: "#0A0A0B"), weak,                  Color(hex: "#0F0F12"),
                    mid,                   hot,                   weak,
                    Color(hex: "#0A0A0B"), mid,                   Color(hex: "#0A0A0B"),
                ]
            )
        } else {
            LinearGradient(
                colors: [
                    accent.color.opacity(accentStrength),
                    Color(hex: "#16161B"),
                    Color(hex: "#0A0A0B"),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var grain: some View {
        Canvas { ctx, size in
            let count = Int((size.width * size.height) / 600)
            var generator = SystemRandomNumberGenerator()
            for _ in 0..<count {
                let x = Double.random(in: 0...size.width, using: &generator)
                let y = Double.random(in: 0...size.height, using: &generator)
                let r = Double.random(in: 0.4...1.2, using: &generator)
                let alpha = Double.random(in: 0.05...0.35, using: &generator)
                let rect = CGRect(x: x, y: y, width: r, height: r)
                ctx.fill(Path(ellipseIn: rect), with: .color(.white.opacity(alpha)))
            }
        }
    }
}

#Preview {
    ZStack {
        GrainyMeshBackground()
        VStack {
            Text("PULSE")
                .font(.system(size: 56, weight: .bold))
                .foregroundStyle(.white)
        }
    }
    .preferredColorScheme(.dark)
}

// MARK: - Animated AI button background

/// Compact, animated mesh + grain. Used as a button background — slowly drifts
/// through accent / cool / warm tones to suggest the orb without dominating.
struct AIButtonMeshBackground: View {
    @Environment(\.pulseAccent) private var accent

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0/30.0)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            ZStack {
                mesh(t: t)
                grain
                    .blendMode(.overlay)
                    .opacity(0.22)
            }
        }
    }

    @ViewBuilder
    private func mesh(t: Double) -> some View {
        if #available(iOS 18.0, *) {
            let s1 = Float((sin(t * 0.6) + 1) / 2)
            let s2 = Float((cos(t * 0.5 + 1) + 1) / 2)
            MeshGradient(
                width: 3, height: 3,
                points: [
                    .init(0.0, 0.0),
                    .init(0.5 + s1 * 0.05, 0.0),
                    .init(1.0, 0.0),
                    .init(0.0, 0.5),
                    .init(0.5, 0.5 + s2 * 0.08),
                    .init(1.0, 0.5),
                    .init(0.0, 1.0),
                    .init(0.5 - s1 * 0.05, 1.0),
                    .init(1.0, 1.0),
                ],
                colors: [
                    accent.color.opacity(0.85),
                    Color(hex: "#7AF0FF"),
                    Color(hex: "#0A0A0B"),

                    Color(hex: "#3B5BFF"),
                    accent.color,
                    Color(hex: "#FF6BD6"),

                    Color(hex: "#0A0A0B"),
                    Color(hex: "#1A1A22"),
                    accent.color.opacity(0.7),
                ]
            )
        } else {
            LinearGradient(
                colors: [accent.color.opacity(0.6), Color(hex: "#3B5BFF"), Color(hex: "#0A0A0B")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        }
    }

    private var grain: some View {
        Canvas { ctx, size in
            let count = Int((size.width * size.height) / 400)
            var generator = SystemRandomNumberGenerator()
            for _ in 0..<count {
                let x = Double.random(in: 0...size.width, using: &generator)
                let y = Double.random(in: 0...size.height, using: &generator)
                let r = Double.random(in: 0.4...1.1, using: &generator)
                let alpha = Double.random(in: 0.08...0.4, using: &generator)
                ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r, height: r)), with: .color(.white.opacity(alpha)))
            }
        }
    }
}
