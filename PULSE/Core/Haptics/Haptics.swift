//
//  Haptics.swift
//  PULSE
//
//  Single haptic helper. Every interaction in the app routes through one of
//  these named feedbacks so we can audit + tune intensity in one place.
//
//  Per the brief:
//   • log set     → soft impact (medium)
//   • PR          → double-tap success
//   • timer end   → three escalating taps
//   • selection   → light tick
//   • warning     → notification warning
//

import UIKit

enum Haptics {

    enum Pattern {
        case selection
        case logSet
        case prHit
        case warning
        case timerEnding
    }

    /// Fire a haptic. No-ops on devices that don't support feedback (iPad, sims).
    @MainActor
    static func play(_ pattern: Pattern) {
        switch pattern {
        case .selection:
            UISelectionFeedbackGenerator().selectionChanged()

        case .logSet:
            let g = UIImpactFeedbackGenerator(style: .medium)
            g.prepare()
            g.impactOccurred()

        case .prHit:
            let g = UINotificationFeedbackGenerator()
            g.prepare()
            g.notificationOccurred(.success)
            // Second tap ~120ms later for the "double" feel.
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(120))
                g.notificationOccurred(.success)
            }

        case .warning:
            let g = UINotificationFeedbackGenerator()
            g.prepare()
            g.notificationOccurred(.warning)

        case .timerEnding:
            // Three escalating taps: light → medium → heavy.
            Task { @MainActor in
                let light = UIImpactFeedbackGenerator(style: .light)
                let medium = UIImpactFeedbackGenerator(style: .medium)
                let heavy = UIImpactFeedbackGenerator(style: .heavy)
                light.prepare(); medium.prepare(); heavy.prepare()
                light.impactOccurred()
                try? await Task.sleep(for: .milliseconds(110))
                medium.impactOccurred()
                try? await Task.sleep(for: .milliseconds(110))
                heavy.impactOccurred()
            }
        }
    }
}
