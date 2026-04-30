//
//  GlassChip.swift
//  PULSE
//
//  Status pill rendered with iOS 26's `.glassEffect()`. Used for floating
//  status indicators (analyzing, recording, syncing) and inline badges.
//

import SwiftUI

struct GlassChip: View {
    let label: String
    var icon: String? = nil
    var tint: Color? = nil
    var prominent: Bool = false

    var body: some View {
        HStack(spacing: 6) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
            }
            Text(label.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .tracking(0.7)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .foregroundStyle(prominent ? (tint.map { _ in PulseColor.bg } ?? .white) : (tint ?? PulseColor.text))
        .glassEffect(prominent ? .regular.tint(tint ?? .accentColor).interactive() : .regular, in: .capsule)
    }
}

/// Coloured tag (Cardio / Muscle / Strength). Solid pastel fill, dark text —
/// matches the badge tags in the reference designs.
struct BadgePill: View {
    enum Tone {
        case cardio, muscle, strength, recovery, custom(Color, Color)

        var fill: Color {
            switch self {
            case .cardio:    return Color(hex: "#D4FF3A")
            case .muscle:    return Color(hex: "#FFB347")
            case .strength:  return Color(hex: "#7AF0FF")
            case .recovery:  return Color(hex: "#A8E6A1")
            case .custom(let f, _): return f
            }
        }
        var ink: Color {
            switch self {
            case .cardio, .strength, .recovery, .muscle: return Color(hex: "#0A0A0B")
            case .custom(_, let i): return i
            }
        }
    }

    let label: String
    let tone: Tone

    var body: some View {
        Text(label.uppercased())
            .font(.system(size: 10, weight: .semibold, design: .rounded))
            .tracking(0.5)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(tone.fill, in: Capsule())
            .foregroundStyle(tone.ink)
    }
}
