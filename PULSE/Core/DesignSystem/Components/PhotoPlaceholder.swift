//
//  PhotoPlaceholder.swift
//  PULSE
//
//  Editorial photo stand-in: a moody linear gradient + film-grain noise.
//  Used until real workout/exercise media is available. Mirrors the JSX
//  `PhotoPlaceholder` moods.
//

import SwiftUI

enum PhotoMood: String, CaseIterable {
    case iron, stride, recover, bench, plate

    var gradient: LinearGradient {
        switch self {
        case .iron:
            return LinearGradient(
                colors: [Color(hex: "#1A1A1F"), Color(hex: "#2A2A32"), Color(hex: "#0A0A0B")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        case .stride:
            return LinearGradient(
                colors: [Color(hex: "#2A1A14"), Color(hex: "#4A2820"), Color(hex: "#0A0A0B")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        case .recover:
            return LinearGradient(
                colors: [Color(hex: "#18221C"), Color(hex: "#0E1614"), Color(hex: "#0A0A0B")],
                startPoint: .top, endPoint: .bottom
            )
        case .bench:
            return LinearGradient(
                colors: [Color(hex: "#16161A"), Color(hex: "#25252B")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        case .plate:
            return LinearGradient(
                colors: [Color(hex: "#2A2520"), Color(hex: "#181613")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        }
    }
}

struct PhotoPlaceholder<Content: View>: View {
    var mood: PhotoMood = .iron
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            mood.gradient
            // Film grain — generated once at initialization with a Canvas, blended over.
            // Cheaper than re-rendering noise every frame. Visual intent from the JSX SVG turbulence.
            FilmGrainOverlay()
                .blendMode(.overlay)
                .opacity(0.35)
            content()
        }
    }
}

private struct FilmGrainOverlay: View {
    var body: some View {
        Canvas { ctx, size in
            // Speckled grain — 600 random dots, fast and good enough.
            var rng = SystemRandomNumberGenerator()
            for _ in 0..<600 {
                let x = Double.random(in: 0..<Double(size.width), using: &rng)
                let y = Double.random(in: 0..<Double(size.height), using: &rng)
                let s = Double.random(in: 0.3...1.4, using: &rng)
                let alpha = Double.random(in: 0.15...0.55, using: &rng)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: x, y: y, width: s, height: s)),
                    with: .color(.white.opacity(alpha))
                )
            }
        }
    }
}

#Preview("Photo moods · dark") {
    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: PulseSpacing.s) {
        ForEach(PhotoMood.allCases, id: \.self) { mood in
            PhotoPlaceholder(mood: mood) {
                VStack {
                    Spacer()
                    HStack {
                        MicroLabel(mood.rawValue.uppercased(), color: .white)
                        Spacer()
                    }
                    .padding()
                }
            }
            .frame(height: 140)
            .clipShape(RoundedRectangle(cornerRadius: PulseRadius.card))
        }
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.dark)
}
