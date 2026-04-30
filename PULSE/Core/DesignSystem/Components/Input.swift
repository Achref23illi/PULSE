//
//  Input.swift
//  PULSE
//
//  Underline-style numeric input used throughout onboarding.
//  Matches `UnderlineField` in primitives.jsx: micro label → big mono value
//  + small unit, separated by a 1pt baseline that turns accent on focus.
//

import SwiftUI

struct UnderlineField: View {
    let label: String
    let value: String
    var unit: String = ""
    var isFocused: Bool = false

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel(label)
            HStack(alignment: .lastTextBaseline, spacing: PulseSpacing.xs) {
                MonoNumber(value, size: 28, weight: .medium, color: PulseColor.text)
                if !unit.isEmpty {
                    MonoNumber(unit, size: 14, weight: .regular, color: PulseColor.text2)
                }
            }
            .padding(.bottom, PulseSpacing.sm)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(isFocused ? accent.color : PulseColor.border)
                    .frame(height: 1)
                    .animation(PulseMotion.standard, value: isFocused)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label), \(value) \(unit)")
    }
}

/// A free-form text input matching the underline field's visual rules,
/// for cases where editable text is needed (e.g. coach name later).
struct UnderlineTextField: View {
    let label: String
    @Binding var text: String
    var placeholder: String = ""

    @FocusState private var focused: Bool
    // `@FocusState` is a SwiftUI property wrapper that tracks focus on
    // text inputs — analogous to a controlled `focused` state in React.

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel(label)
            TextField(placeholder, text: $text)
                .font(PulseFont.monoInput)
                .foregroundStyle(PulseColor.text)
                .focused($focused)
                .padding(.bottom, PulseSpacing.sm)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(focused ? accent.color : PulseColor.border)
                        .frame(height: 1)
                        .animation(PulseMotion.standard, value: focused)
                }
        }
        .accessibilityLabel(label)
    }
}

#Preview("Input · dark") {
    VStack(spacing: PulseSpacing.xl3) {
        UnderlineField(label: "Bodyweight", value: "82", unit: "kg", isFocused: true)
        UnderlineField(label: "Height", value: "178", unit: "cm")
        UnderlineField(label: "Training age", value: "7", unit: "years")
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.dark)
}

#Preview("Input · light") {
    VStack(spacing: PulseSpacing.xl3) {
        UnderlineField(label: "Bodyweight", value: "82", unit: "kg", isFocused: true)
        UnderlineField(label: "Height", value: "178", unit: "cm")
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.light)
}
