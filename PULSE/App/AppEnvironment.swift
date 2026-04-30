//
//  AppEnvironment.swift
//  PULSE
//
//  Shared singletons (AI client, haptics, audio, persistence) are hung off
//  SwiftUI's Environment so views can read them via `@Environment(\.something)`.
//  Phase 0 is intentionally empty — entries get added as their owners land
//  (Haptics in Phase 1, AIClient in Phase 6, etc.).
//

import SwiftUI

// `EnvironmentKey` is SwiftUI's typed-key pattern for the environment dictionary —
// each shared dependency declares a key + default value here, then a matching
// `EnvironmentValues` extension exposes it as `\.keyName`.
//
// Example (commented until Haptics lands):
//
//     private struct HapticsKey: EnvironmentKey {
//         static let defaultValue: Haptics = .live
//     }
//
//     extension EnvironmentValues {
//         var haptics: Haptics {
//             get { self[HapticsKey.self] }
//             set { self[HapticsKey.self] = newValue }
//         }
//     }

enum AppEnvironment {
    // Namespace for environment-related helpers. Currently empty by design.
}
