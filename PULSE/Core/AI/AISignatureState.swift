//
//  AISignatureState.swift
//  PULSE
//
//  The five drive states for the persistent AI signature element.
//  Mirrors `state` in `ai-signature.jsx`. State transitions are smooth — the
//  view interpolates between target amplitudes/scales rather than jumping.
//

import Foundation

enum AISignatureState: String, CaseIterable, Hashable, Identifiable {
    /// Slow ambient breath. Default state on every screen.
    case idle
    /// Reactive waveform — bars modulate to mic amplitude (or fake amplitude in previews).
    case listening
    /// Ring tightens and rotates while the model is reasoning.
    case analyzing
    /// Bars amplify to TTS playback envelope.
    case speaking
    /// Single bright pulse — insight delivered. Decays back to idle.
    case insight

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .idle:      return "Idle"
        case .listening: return "Listening"
        case .analyzing: return "Analyzing"
        case .speaking:  return "Speaking"
        case .insight:   return "Insight"
        }
    }
}
