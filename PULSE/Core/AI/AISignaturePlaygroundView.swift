//
//  AISignaturePlaygroundView.swift
//  PULSE
//
//  Engineering surface for cycling through every AI signature state and
//  tweaking parameters live. Reachable from `DesignSystemGalleryView`.
//

import SwiftUI

#if DEBUG
struct AISignaturePlaygroundView: View {

    @State private var state: AISignatureState = .idle
    @State private var size: CGFloat = 120
    @State private var fakeAmplitude: Double = 0.6
    @State private var driveByAmplitude: Bool = false
    @State private var accent: PulseAccent = .volt

    var body: some View {
        ScrollView {
            VStack(spacing: PulseSpacing.xl3) {
                preview
                stateGrid
                controls
            }
            .padding(PulseSpacing.xl2)
            .frame(maxWidth: .infinity)
        }
        .background(PulseColor.bg)
        .navigationTitle("AI signature")
        .navigationBarTitleDisplayMode(.inline)
        .pulseAccent(accent)
    }

    private var preview: some View {
        VStack(spacing: PulseSpacing.l) {
            AISignature(
                state: state,
                size: size,
                amplitude: driveByAmplitude ? fakeAmplitude : nil
            )
            .frame(height: 220)

            MicroLabel(state.displayName, color: accent.color)
        }
    }

    private var stateGrid: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel("State")
            HStack(spacing: PulseSpacing.s) {
                ForEach(AISignatureState.allCases) { s in
                    Button {
                        withAnimation(PulseMotion.standard) {
                            state = s
                        }
                    } label: {
                        VStack(spacing: PulseSpacing.xs) {
                            AISignature(state: s, size: 36)
                            Text(s.displayName)
                                .font(PulseFont.bodySmall)
                                .foregroundStyle(s == state ? accent.color : PulseColor.text2)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, PulseSpacing.s)
                        .background(
                            RoundedRectangle(cornerRadius: PulseRadius.button, style: .continuous)
                                .fill(PulseColor.card)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: PulseRadius.button, style: .continuous)
                                .strokeBorder(s == state ? accent.color : Color.clear, lineWidth: 1)
                        )
                    }
                    .buttonStyle(PressableButtonStyle())
                }
            }
        }
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.l) {
            VStack(alignment: .leading, spacing: PulseSpacing.s) {
                MicroLabel("Size")
                Slider(value: $size, in: 24...240, step: 4)
                    .tint(accent.color)
                MonoNumber("\(Int(size))pt", size: 14, color: PulseColor.text2)
            }

            VStack(alignment: .leading, spacing: PulseSpacing.s) {
                MicroLabel("Drive by amplitude")
                Toggle(isOn: $driveByAmplitude) {
                    Text("Use slider value (otherwise internal sine)")
                        .font(PulseFont.bodySmall)
                        .foregroundStyle(PulseColor.text2)
                }
                .tint(accent.color)
                if driveByAmplitude {
                    Slider(value: $fakeAmplitude, in: 0...1)
                        .tint(accent.color)
                    MonoNumber(String(format: "%.2f", fakeAmplitude), size: 14, color: PulseColor.text2)
                }
            }

            VStack(alignment: .leading, spacing: PulseSpacing.s) {
                MicroLabel("Accent")
                Picker("Accent", selection: $accent) {
                    ForEach(PulseAccent.allCases) { a in Text(a.displayName).tag(a) }
                }
                .pickerStyle(.segmented)
            }
        }
    }
}

#Preview("Playground · dark") {
    NavigationStack {
        AISignaturePlaygroundView()
    }
    .preferredColorScheme(.dark)
}
#endif
