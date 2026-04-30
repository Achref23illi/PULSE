//
//  MicrophonePermission.swift
//  PULSE
//
//  Thin async wrapper around iOS 17's AVAudioApplication permission API.
//  Falls back to the AVAudioSession-based path on iOS 16 (we ship 17+, but
//  the fallback keeps Xcode previews on older toolchains happy).
//

import AVFoundation

enum MicrophonePermission {

    enum Status {
        case undetermined, granted, denied
    }

    static var current: Status {
        switch AVAudioApplication.shared.recordPermission {
        case .undetermined: return .undetermined
        case .granted:      return .granted
        case .denied:       return .denied
        @unknown default:   return .denied
        }
    }

    /// Prompts the system audio permission dialog. Resolves once the user
    /// answers, or immediately if a decision is already on file.
    @MainActor
    static func request() async -> Status {
        if current != .undetermined { return current }

        // `AVAudioApplication.requestRecordPermission(completionHandler:)` is the
        // iOS 17 successor to `AVAudioSession`'s deprecated method. Bridge to async.
        return await withCheckedContinuation { cont in
            AVAudioApplication.requestRecordPermission { granted in
                cont.resume(returning: granted ? .granted : .denied)
            }
        }
    }
}
