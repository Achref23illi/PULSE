//
//  BaselineView.swift
//  PULSE
//
//  Screen 3 — capture bodyweight, height, training age via underline
//  fields paired with thin sliders. Numbers update live on the input.
//

import SwiftUI

struct BaselineView: View {

    @Environment(OnboardingState.self) private var state

    @State private var weight: Double = 82
    @State private var height: Double = 178
    @State private var age: Double = 7
    @State private var focus: Field? = .weight

    private enum Field { case weight, height, age }

    var body: some View {
        ZStack {
            PulseColor.bg.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                header
                    .padding(.horizontal, PulseSpacing.xl2)
                    .padding(.top, PulseSpacing.s)
                    .padding(.bottom, PulseSpacing.xl3)

                fields
                    .padding(.horizontal, PulseSpacing.xl2)

                Spacer()

                PrimaryButton(title: "Continue") {
                    state.draft.baseline = UserBaseline(
                        bodyweightKg: Int(weight),
                        heightCm: Int(height),
                        trainingAgeYears: Int(age)
                    )
                    state.advance(from: .baseline)
                }
                .padding(.horizontal, PulseSpacing.xl2)
                .padding(.bottom, PulseSpacing.xl4)
            }
            .padding(.top, PulseSpacing.xl4)
        }
        .navigationBarBackButtonHidden()
        .toolbar { backToolbar }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel("Step 2 / 3")
            Text("Baseline.")
                .font(PulseFont.title1)
                .tracking(PulseTracking.display(forSize: 30))
                .foregroundStyle(PulseColor.text)
            Text("Calibrate the model. Numbers will refine themselves over time.")
                .font(PulseFont.bodySmall)
                .foregroundStyle(PulseColor.text2)
                .padding(.top, PulseSpacing.s)
        }
    }

    private var fields: some View {
        VStack(spacing: PulseSpacing.xl3) {
            fieldRow(label: "Bodyweight", value: $weight, unit: "kg", range: 40...160, field: .weight)
            fieldRow(label: "Height", value: $height, unit: "cm", range: 140...210, field: .height)
            fieldRow(label: "Training age", value: $age, unit: "years", range: 0...25, field: .age)
        }
    }

    private func fieldRow(
        label: String,
        value: Binding<Double>,
        unit: String,
        range: ClosedRange<Double>,
        field: Field
    ) -> some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            UnderlineField(
                label: label,
                value: String(Int(value.wrappedValue)),
                unit: unit,
                isFocused: focus == field
            )
            ThinSlider(value: value, range: range)
                .onChange(of: value.wrappedValue) { _, _ in
                    focus = field
                }
        }
    }

    @ToolbarContentBuilder
    private var backToolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                state.path.removeLast()
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundStyle(PulseColor.text2)
            }
        }
    }
}

/// 1pt baseline, accent fill from start to thumb, 8pt accent dot. Mirrors
/// the JSX `sliderTrack` exactly. Wraps an invisible UISlider via SwiftUI's
/// `Slider` for accessibility + drag handling.
private struct ThinSlider: View {
    @Binding var value: Double
    let range: ClosedRange<Double>

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        GeometryReader { proxy in
            let pct = CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound))
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(PulseColor.border)
                    .frame(height: 1)
                Rectangle()
                    .fill(accent.color)
                    .frame(width: max(0, proxy.size.width * pct), height: 1)
                Circle()
                    .fill(accent.color)
                    .frame(width: 8, height: 8)
                    .offset(x: max(0, proxy.size.width * pct - 4))
            }
            .frame(height: 28)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { g in
                        let raw = max(0, min(proxy.size.width, g.location.x))
                        let p = Double(raw / proxy.size.width)
                        value = range.lowerBound + p * (range.upperBound - range.lowerBound)
                    }
            )
        }
        .frame(height: 28)
        .accessibilityElement()
        .accessibilityValue(String(Int(value)))
        .accessibilityAdjustableAction { dir in
            switch dir {
            case .increment: value = min(range.upperBound, value + 1)
            case .decrement: value = max(range.lowerBound, value - 1)
            @unknown default: break
            }
        }
    }
}

#Preview {
    OnboardingFlowView { _ in }
}
