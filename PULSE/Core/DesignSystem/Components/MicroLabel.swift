//
//  MicroLabel.swift
//  PULSE
//
//  The small uppercase label used everywhere ("STEP 1 / 3", "TODAY", "JUMP TO").
//  11pt / 600 weight / 0.08em tracking / uppercase. Defaults to text3 color.
//

import SwiftUI

struct MicroLabel: View {
    let text: String
    var color: Color = PulseColor.text3

    init(_ text: String, color: Color = PulseColor.text3) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text.uppercased())
            .font(PulseFont.microLabel)
            .tracking(PulseTracking.micro(forSize: 11))
            .foregroundStyle(color)
            .accessibilityAddTraits(.isHeader)
    }
}

#Preview("MicroLabel · dark") {
    VStack(alignment: .leading, spacing: PulseSpacing.m) {
        MicroLabel("Step 1 / 3")
        MicroLabel("Today", color: PulseColor.text)
        MicroLabel("Live", color: PulseAccent.volt.color)
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.dark)
}

#Preview("MicroLabel · light") {
    VStack(alignment: .leading, spacing: PulseSpacing.m) {
        MicroLabel("Step 1 / 3")
        MicroLabel("Today", color: PulseColor.text)
        MicroLabel("Live", color: PulseAccent.volt.color)
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.light)
}
