//
//  Typography.swift
//  PULSE
//
//  Typography tokens. The design uses Geist (display + body) and Geist Mono
//  (numeric/code). Until those .otf files are added to the bundle, we fall
//  back to SF Pro / SF Mono — the visual character is close (geometric sans,
//  tight spacing) and we'll swap in Geist transparently in Resources/Fonts.
//

import SwiftUI

// MARK: - Font family wiring

enum PulseFontFamily {
    /// Returns true if a Geist face is registered with the system.
    /// Used by `PulseFont` to decide between custom + system fallback at runtime.
    static let hasGeist: Bool = {
        UIFont.fontNames(forFamilyName: "Geist").isEmpty == false
    }()

    static let hasGeistMono: Bool = {
        UIFont.fontNames(forFamilyName: "Geist Mono").isEmpty == false
    }()
}

/// Builders for every type ramp in the design. Feature code calls these,
/// never `Font.system(size:)` directly.
///
/// Sizes and weights are pulled directly from the design source — see
/// `screens-onboarding.jsx`, `primitives.jsx`, etc. Where the design uses a
/// CSS letter-spacing, the SwiftUI equivalent is set on the view via
/// `.tracking(_:)` — tracking values live in `Typography.Tracking` below.
enum PulseFont {

    // MARK: Display

    /// Largest display style. ~96pt mono — used for hero stat in Insights.
    /// Tabular nums applied via `.monospacedDigit()` in Typography.swift modifiers.
    static let displayHero = mono(size: 96, weight: .medium)

    /// Big screen titles, e.g. "What are you training for?" — 30/600.
    static let title1 = display(size: 30, weight: .semibold)

    /// 28/500 — onboarding cold-open headline.
    static let title2 = display(size: 28, weight: .medium)

    /// 26/600 — secondary hero titles.
    static let title3 = display(size: 26, weight: .semibold)

    // MARK: Body

    /// Default body — 16/400.
    static let body = body(size: 16, weight: .regular)

    /// 15/400 — descriptive paragraphs in onboarding.
    static let bodyLarge = body(size: 15, weight: .regular)

    /// 14/400 — secondary descriptions.
    static let bodySmall = body(size: 14, weight: .regular)

    /// 16/600 — primary button label.
    static let buttonPrimary = body(size: 16, weight: .semibold)

    /// 16/500 — ghost button label.
    static let buttonGhost = body(size: 16, weight: .medium)

    // MARK: Mono

    /// 11/500 — used in pills.
    static let monoPill = mono(size: 11, weight: .medium)

    /// 14/400 — small mono unit labels.
    static let monoUnitSmall = mono(size: 14, weight: .regular)

    /// 16/500 — default mono number.
    static let monoNumber = mono(size: 16, weight: .medium)

    /// 28/500 — input field number.
    static let monoInput = mono(size: 28, weight: .medium)

    // MARK: Micro label

    /// 11/600 uppercase micro label. Always paired with `Typography.Tracking.micro`.
    static let microLabel = body(size: 11, weight: .semibold)

    // MARK: - Builders

    private static func display(size: CGFloat, weight: Font.Weight) -> Font {
        if PulseFontFamily.hasGeist {
            return .custom("Geist", size: size).weight(weight)
        }
        // SF Pro Rounded reads close to Geist's geometric character.
        return .system(size: size, weight: weight, design: .default)
    }

    private static func body(size: CGFloat, weight: Font.Weight) -> Font {
        if PulseFontFamily.hasGeist {
            return .custom("Geist", size: size).weight(weight)
        }
        return .system(size: size, weight: weight, design: .default)
    }

    private static func mono(size: CGFloat, weight: Font.Weight) -> Font {
        if PulseFontFamily.hasGeistMono {
            return .custom("Geist Mono", size: size).weight(weight)
        }
        // `.monospaced` matches SF Mono — same geometric / tabular feel as Geist Mono.
        return .system(size: size, weight: weight, design: .monospaced)
    }
}

// MARK: - Tracking (letter spacing)

/// Tracking values, matched 1:1 with the CSS `letter-spacing` values in the
/// design. Apply via `.tracking(...)` after setting the font.
enum PulseTracking {
    /// `letter-spacing: -0.025em` — display titles.
    /// SwiftUI tracking is an absolute point value, so we return a multiplier
    /// of the font size; helpers below combine font + tracking.
    static func display(forSize size: CGFloat) -> CGFloat { size * -0.025 }

    /// `letter-spacing: -0.01em` — body / button text.
    static func body(forSize size: CGFloat) -> CGFloat { size * -0.01 }

    /// `letter-spacing: 0.08em` — uppercase micro labels.
    static func micro(forSize size: CGFloat) -> CGFloat { size * 0.08 }

    /// `letter-spacing: 0.04em` — small mono labels.
    static func monoSmall(forSize size: CGFloat) -> CGFloat { size * 0.04 }

    /// `letter-spacing: 0.02em` — pill mono labels.
    static func pill(forSize size: CGFloat) -> CGFloat { size * 0.02 }
}
