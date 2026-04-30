//
//  FloatingActionButton.swift
//  PULSE
//
//  Circular Liquid Glass action button. Used as a "talk to coach" shortcut
//  floating above the tab bar, and on the workout summary as a "share".
//

import SwiftUI

struct FloatingActionButton: View {
    let icon: String
    var size: CGFloat = 56
    var tint: Color? = nil
    var prominent: Bool = false
    var action: () -> Void

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        let resolvedTint = tint ?? accent.color
        return Group {
            if prominent {
                Button(action: action) {
                    Image(systemName: icon)
                        .font(.system(size: size * 0.36, weight: .semibold))
                        .frame(width: size, height: size)
                }
                .buttonStyle(.glassProminent)
                .foregroundStyle(accent.ink)
            } else {
                Button(action: action) {
                    Image(systemName: icon)
                        .font(.system(size: size * 0.36, weight: .semibold))
                        .frame(width: size, height: size)
                }
                .buttonStyle(.glass)
                .foregroundStyle(PulseColor.text)
            }
        }
        .controlSize(.large)
        .buttonBorderShape(.circle)
        .tint(resolvedTint)
    }
}
