//
//  Colors.swift
//  PULSE
//
//  Color tokens, transcribed verbatim from the design's `tokens.js`.
//  Dark and light palettes are wired as dynamic colors so SwiftUI flips them
//  automatically with `colorScheme`. Accent is themeable via `\.pulseAccent`.
//

import SwiftUI
import UIKit

// MARK: - Hex helper

extension Color {
    /// Construct a Color from a 6-digit hex string (e.g. "#0A0A0B" or "0A0A0B").
    /// Crashes on malformed input — by design; tokens are compile-time constants.
    init(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if s.hasPrefix("#") { s.removeFirst() }
        precondition(s.count == 6, "Color(hex:) expects a 6-digit hex string, got \(hex)")
        var rgb: UInt64 = 0
        Scanner(string: s).scanHexInt64(&rgb)
        let r = Double((rgb & 0xFF0000) >> 16) / 255
        let g = Double((rgb & 0x00FF00) >> 8) / 255
        let b = Double(rgb & 0x0000FF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1)
    }
}

// MARK: - Accent

/// The three brand accents from the design. VOLT is the default brand mark;
/// CORAL and PLASMA are alternates exposed for theming experiments and
/// occasional accent moments.
enum PulseAccent: String, CaseIterable, Identifiable, Hashable {
    case volt
    case coral
    case plasma

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .volt:   return "VOLT"
        case .coral:  return "CORAL"
        case .plasma: return "PLASMA"
        }
    }

    /// Foreground accent.
    var color: Color {
        switch self {
        case .volt:   return Color(hex: "#D4FF3A")
        case .coral:  return Color(hex: "#FF4D2E")
        case .plasma: return Color(hex: "#7AF0FF")
        }
    }

    /// Ink color for text/icons placed on top of the accent fill.
    /// Matches `accentInk` from `tokens.js`.
    var ink: Color {
        switch self {
        case .volt:   return Color(hex: "#0A0A0B")
        case .coral:  return Color(hex: "#FFFFFF")
        case .plasma: return Color(hex: "#0A0A0B")
        }
    }
}

// MARK: - Environment plumbing

private struct PulseAccentKey: EnvironmentKey {
    // Default brand accent — matches `TWEAK_DEFAULTS.accent = 'volt'` in PULSE.html.
    static let defaultValue: PulseAccent = .volt
}

extension EnvironmentValues {
    /// The currently active accent. Inject with `.pulseAccent(.coral)` etc.
    var pulseAccent: PulseAccent {
        get { self[PulseAccentKey.self] }
        set { self[PulseAccentKey.self] = newValue }
    }
}

extension View {
    func pulseAccent(_ accent: PulseAccent) -> some View {
        environment(\.pulseAccent, accent)
    }
}

// MARK: - Palette

/// All semantic color tokens used in the app. Surface tokens are dynamic
/// (auto dark/light); accent + status colors are mode-invariant.
///
/// Always read colors through this enum. Inline `Color(hex:)` is forbidden
/// in feature code (see `.swiftlint.yml` would-be rule, enforced by review).
enum PulseColor {

    // MARK: Surfaces (dark / light dynamic pair)

    static let bg      = dynamic(dark: "#0A0A0B", light: "#FAFAF7")
    static let surface = dynamic(dark: "#131316", light: "#FFFFFF")
    static let card    = dynamic(dark: "#1C1C20", light: "#FFFFFF")
    static let border  = dynamic(dark: "#26262C", light: "#E6E4DD")

    // MARK: Text

    static let text  = dynamic(dark: "#FFFFFF", light: "#0A0A0B")
    static let text2 = dynamic(dark: "#9B9BA3", light: "#56565E")
    static let text3 = dynamic(dark: "#5C5C64", light: "#9B9BA3")

    // MARK: Status (mode-invariant per design)

    static let success = Color(hex: "#34D399")
    static let caution = Color(hex: "#F59E0B")
    static let error   = Color(hex: "#EF4444")

    // MARK: Helpers

    /// Build a dynamic color that resolves per `userInterfaceStyle`.
    /// Uses UIColor dynamic provider because SwiftUI's `Color(uiColor:)`
    /// passes that through, so dark/light swap is automatic.
    private static func dynamic(dark: String, light: String) -> Color {
        let darkUI = UIColor(Color(hex: dark))
        let lightUI = UIColor(Color(hex: light))
        return Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark ? darkUI : lightUI
        })
    }
}
