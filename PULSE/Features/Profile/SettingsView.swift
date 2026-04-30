//
//  SettingsView.swift
//  PULSE
//
//  Settings deep dive: coach personality, equipment, integrations, units.
//

import SwiftUI

struct SettingsView: View {

    @Environment(\.pulseAccent) private var accent
    @Environment(User.self) private var user

    @State private var coachStyle: CoachStyle = .direct
    @State private var voiceEnabled = true
    @State private var weightUnit: WeightUnit = .kg
    @State private var distanceUnit: DistanceUnit = .km
    @State private var hapticsEnabled = true

    enum CoachStyle: String, CaseIterable, Identifiable {
        case direct, encouraging, technical, minimal
        var id: String { rawValue }
        var label: String { rawValue.capitalized }
    }
    enum WeightUnit: String, CaseIterable, Identifiable { case kg, lb; var id: String { rawValue } }
    enum DistanceUnit: String, CaseIterable, Identifiable { case km, mi; var id: String { rawValue } }

    private let equipment = ["Barbell", "Dumbbells", "Pull-up bar", "Cable stack", "Kettlebells", "Sled"]

    var body: some View {
        ScrollView {
            VStack(spacing: PulseSpacing.xl3) {
                section(label: "APPEARANCE") {
                    themeRow
                }

                section(label: "COACH") {
                    pickerRow(label: "Personality", selection: $coachStyle, options: CoachStyle.allCases) { $0.label }
                    toggleRow(label: "Voice cues during sets", isOn: $voiceEnabled)
                }

                section(label: "EQUIPMENT") {
                    FlowLayout(spacing: 6) {
                        ForEach(equipment, id: \.self) { eq in
                            BadgePill(label: eq, tone: .strength)
                        }
                    }
                    .padding(.vertical, 4)
                }

                section(label: "UNITS") {
                    pickerRow(label: "Weight", selection: $weightUnit, options: WeightUnit.allCases) { $0.rawValue.uppercased() }
                    pickerRow(label: "Distance", selection: $distanceUnit, options: DistanceUnit.allCases) { $0.rawValue.uppercased() }
                }

                section(label: "INTEGRATIONS") {
                    integrationRow(name: "Apple Health", connected: true, icon: "heart.fill", tint: Color(hex: "#FF4D6E"))
                    integrationRow(name: "Whoop", connected: true, icon: "waveform", tint: Color(hex: "#7AF0FF"))
                    integrationRow(name: "Garmin", connected: false, icon: "figure.run", tint: Color(hex: "#7AF0FF"))
                    integrationRow(name: "Strava", connected: false, icon: "figure.outdoor.cycle", tint: Color(hex: "#FFB347"))
                }

                section(label: "APP") {
                    toggleRow(label: "Haptics", isOn: $hapticsEnabled)
                }

                section(label: "ABOUT") {
                    plainRow(label: "Version", value: "0.1.0")
                    plainRow(label: "Build", value: "100")
                    Button("Sign out") { }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(PulseColor.error)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, PulseSpacing.l)
                        .padding(.vertical, 14)
                }
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
    }

    private var themeRow: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            HStack {
                Text("Theme")
                    .font(PulseFont.bodyLarge)
                    .foregroundStyle(PulseColor.text)
                Spacer()
            }
            HStack(spacing: 6) {
                ForEach(ThemePreference.allCases) { pref in
                    themeChip(pref)
                }
            }
        }
        .padding(.horizontal, PulseSpacing.l)
        .padding(.vertical, 14)
    }

    @ViewBuilder
    private func themeChip(_ pref: ThemePreference) -> some View {
        let active = user.theme == pref
        if active {
            Button {
                Haptics.play(.selection)
                user.theme = pref
            } label: {
                Text(pref.label)
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.small)
            .buttonBorderShape(.capsule)
            .tint(accent.color)
            .foregroundStyle(accent.ink)
        } else {
            Button {
                Haptics.play(.selection)
                user.theme = pref
            } label: {
                Text(pref.label)
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
            }
            .buttonStyle(.glass)
            .controlSize(.small)
            .buttonBorderShape(.capsule)
            .foregroundStyle(PulseColor.text)
        }
    }

    // MARK: Building blocks

    private func section<Content: View>(label: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel(label)
            VStack(spacing: 0) {
                content()
            }
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(PulseColor.card)
            )
        }
    }

    private func toggleRow(label: String, isOn: Binding<Bool>) -> some View {
        HStack {
            Text(label)
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text)
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(accent.color)
        }
        .padding(.horizontal, PulseSpacing.l)
        .padding(.vertical, 12)
    }

    private func pickerRow<T: Hashable>(label: String, selection: Binding<T>, options: [T], display: @escaping (T) -> String) -> some View {
        HStack {
            Text(label)
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text)
            Spacer()
            Picker(label, selection: selection) {
                ForEach(options, id: \.self) { opt in
                    Text(display(opt)).tag(opt)
                }
            }
            .pickerStyle(.menu)
            .tint(accent.color)
        }
        .padding(.horizontal, PulseSpacing.l)
        .padding(.vertical, 8)
    }

    private func plainRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text)
            Spacer()
            Text(value)
                .font(.system(size: 13, design: .monospaced))
                .foregroundStyle(PulseColor.text2)
        }
        .padding(.horizontal, PulseSpacing.l)
        .padding(.vertical, 12)
    }

    private func integrationRow(name: String, connected: Bool, icon: String, tint: Color) -> some View {
        HStack(spacing: PulseSpacing.l) {
            ZStack {
                Circle().fill(tint.opacity(0.15))
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(tint)
            }
            .frame(width: 30, height: 30)

            Text(name)
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text)
            Spacer()
            if connected {
                Text("CONNECTED")
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .tracking(0.5)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(accent.color.opacity(0.18), in: Capsule())
                    .foregroundStyle(accent.color)
            } else {
                Button("Connect") { }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(accent.color)
            }
        }
        .padding(.horizontal, PulseSpacing.l)
        .padding(.vertical, 12)
    }
}

/// Re-declared here to keep the file self-contained for the gallery preview.
/// (The same FlowLayout exists in WellnessCheckInView, but it's `private`.)
private struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        var height: CGFloat = 0
        var rowHeight: CGFloat = 0
        var x: CGFloat = 0
        for view in subviews {
            let s = view.sizeThatFits(.unspecified)
            if x + s.width > width {
                height += rowHeight + spacing
                rowHeight = 0
                x = 0
            }
            x += s.width + spacing
            rowHeight = max(rowHeight, s.height)
        }
        height += rowHeight
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x: CGFloat = bounds.minX
        var y: CGFloat = bounds.minY
        var rowHeight: CGFloat = 0
        for view in subviews {
            let s = view.sizeThatFits(.unspecified)
            if x + s.width > bounds.maxX {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(s))
            x += s.width + spacing
            rowHeight = max(rowHeight, s.height)
        }
    }
}

#Preview {
    NavigationStack { SettingsView() }
        .preferredColorScheme(.dark)
}
