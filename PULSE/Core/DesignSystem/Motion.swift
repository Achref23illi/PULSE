//
//  Motion.swift
//  PULSE
//
//  Animation primitives. The design uses a single base curve and duration:
//  `cubic-bezier(0.32, 0.72, 0, 1)` at `280ms`. SwiftUI's `Animation.timingCurve`
//  takes the same control points, so the easing is preserved exactly.
//

import SwiftUI

enum PulseMotion {

    /// Base duration — 280ms. Matches `--dur` in the design tokens.
    static let baseDuration: Double = 0.28

    /// Slow, expressive transitions (e.g. screen reveals). 800ms.
    static let slowDuration: Double = 0.80

    /// Long fades for cinematic moments (cold-open headline reveal). 1200ms.
    static let cinematicDuration: Double = 1.20

    // MARK: Curves

    /// Default ease — `cubic-bezier(0.32, 0.72, 0, 1)`. Snappy out, soft in.
    static let standard = Animation.timingCurve(0.32, 0.72, 0, 1, duration: baseDuration)

    /// Same curve, slow duration — for layered reveals.
    static let slow = Animation.timingCurve(0.32, 0.72, 0, 1, duration: slowDuration)

    /// Same curve, cinematic duration — for first-impression beats.
    static let cinematic = Animation.timingCurve(0.32, 0.72, 0, 1, duration: cinematicDuration)

    /// Subtle press / scale interaction.
    static let press = Animation.timingCurve(0.32, 0.72, 0, 1, duration: 0.12)
}
