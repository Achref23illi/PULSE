//
//  DesignSystemGalleryView.swift
//  PULSE
//
//  Hidden engineering surface that renders every design-system component
//  in every state. Reachable from `RootView` via a long-press on the wordmark
//  in `#if DEBUG` builds. Not part of the user-facing app — purely internal.
//

import SwiftUI

#if DEBUG
struct DesignSystemGalleryView: View {

    @State private var accent: PulseAccent = .volt
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                    accentPicker
                    section("Typography") { typographyDemo }
                    section("Buttons · Primary") { primaryButtons }
                    section("Buttons · Ghost") { ghostButtons }
                    section("Cards") { cards }
                    section("Inputs") { inputs }
                    section("Mono numbers") { monoNumbers }
                    section("Micro labels") { microLabels }
                    section("Color tokens") { colorTokens }
                }
                .padding(PulseSpacing.xl2)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(PulseColor.bg)
            .navigationTitle("Design system")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(PulseColor.text)
                }
            }
            .pulseAccent(accent)
        }
    }

    // MARK: Sections

    private func section<Content: View>(
        _ title: String,
        @ViewBuilder _ content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: PulseSpacing.l) {
            MicroLabel(title)
            content()
        }
    }

    private var accentPicker: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel("Accent")
            Picker("Accent", selection: $accent) {
                ForEach(PulseAccent.allCases) { a in
                    Text(a.displayName).tag(a)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var typographyDemo: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            sample("Title 1", font: PulseFont.title1, tracking: PulseTracking.display(forSize: 30))
            sample("Title 2", font: PulseFont.title2, tracking: PulseTracking.display(forSize: 28))
            sample("Title 3", font: PulseFont.title3, tracking: PulseTracking.display(forSize: 26))
            sample("Body large", font: PulseFont.bodyLarge, tracking: PulseTracking.body(forSize: 15))
            sample("Body", font: PulseFont.body, tracking: PulseTracking.body(forSize: 16))
            sample("Body small", font: PulseFont.bodySmall, tracking: PulseTracking.body(forSize: 14))
        }
    }

    private func sample(_ label: String, font: Font, tracking: CGFloat) -> some View {
        Text(label)
            .font(font)
            .tracking(tracking)
            .foregroundStyle(PulseColor.text)
    }

    private var primaryButtons: some View {
        VStack(spacing: PulseSpacing.m) {
            PrimaryButton(title: "Continue") {}
            PrimaryButton(title: "Loading", isLoading: true) {}
            PrimaryButton(title: "Disabled") {}.disabled(true)
            HStack {
                PrimaryButton(title: "Inline", fullWidth: false) {}
                Spacer()
            }
        }
    }

    private var ghostButtons: some View {
        VStack(spacing: PulseSpacing.m) {
            GhostButton(title: "Begin") {}
            GhostButton(title: "Maybe later") {}
            GhostButton(title: "Disabled") {}.disabled(true)
        }
    }

    private var cards: some View {
        VStack(spacing: PulseSpacing.m) {
            Card {
                VStack(alignment: .leading, spacing: PulseSpacing.s) {
                    MicroLabel("Today")
                    Text("Push day · 6 exercises")
                        .font(PulseFont.title3)
                        .foregroundStyle(PulseColor.text)
                    Text("Bench · Overhead · Incline DB · Triceps · Rear delts · Plank")
                        .font(PulseFont.bodySmall)
                        .foregroundStyle(PulseColor.text2)
                }
            }
            Card(onTap: {}) {
                HStack {
                    VStack(alignment: .leading, spacing: PulseSpacing.xxs) {
                        MicroLabel("Tappable")
                        Text("Press me")
                            .font(PulseFont.body)
                            .foregroundStyle(PulseColor.text)
                    }
                    Spacer()
                    MonoNumber("→", size: 16, color: PulseColor.text2)
                }
            }
        }
    }

    private var inputs: some View {
        VStack(spacing: PulseSpacing.xl3) {
            UnderlineField(label: "Bodyweight", value: "82", unit: "kg", isFocused: true)
            UnderlineField(label: "Height", value: "178", unit: "cm")
            UnderlineField(label: "Training age", value: "7", unit: "years")
        }
    }

    private var monoNumbers: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MonoNumber("128", size: 16)
            MonoNumber("82.5", size: 28)
            MonoNumber("9842", size: 56)
            MonoNumber("9842", size: 96, weight: .medium)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
    }

    private var microLabels: some View {
        HStack(spacing: PulseSpacing.xl) {
            MicroLabel("Step 1 / 3")
            MicroLabel("Today", color: PulseColor.text)
            MicroLabel("Live", color: accent.color)
        }
    }

    private var colorTokens: some View {
        let surfaces: [(String, Color)] = [
            ("bg", PulseColor.bg),
            ("surface", PulseColor.surface),
            ("card", PulseColor.card),
            ("border", PulseColor.border),
        ]
        let texts: [(String, Color)] = [
            ("text", PulseColor.text),
            ("text2", PulseColor.text2),
            ("text3", PulseColor.text3),
        ]
        let status: [(String, Color)] = [
            ("success", PulseColor.success),
            ("caution", PulseColor.caution),
            ("error", PulseColor.error),
        ]

        return VStack(alignment: .leading, spacing: PulseSpacing.l) {
            swatchRow(title: "Surfaces", entries: surfaces)
            swatchRow(title: "Text", entries: texts)
            swatchRow(title: "Status", entries: status)
            swatchRow(title: "Accents", entries: PulseAccent.allCases.map { ($0.displayName, $0.color) })
        }
    }

    private func swatchRow(title: String, entries: [(String, Color)]) -> some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel(title)
            HStack(spacing: PulseSpacing.s) {
                ForEach(entries, id: \.0) { name, color in
                    VStack(spacing: PulseSpacing.xs) {
                        RoundedRectangle(cornerRadius: PulseRadius.small, style: .continuous)
                            .fill(color)
                            .overlay(
                                RoundedRectangle(cornerRadius: PulseRadius.small, style: .continuous)
                                    .strokeBorder(PulseColor.border.opacity(0.5), lineWidth: 1)
                            )
                            .frame(width: 56, height: 56)
                        Text(name)
                            .font(PulseFont.bodySmall)
                            .foregroundStyle(PulseColor.text2)
                    }
                }
            }
        }
    }
}

#Preview("Gallery · dark") {
    DesignSystemGalleryView()
        .preferredColorScheme(.dark)
}

#Preview("Gallery · light") {
    DesignSystemGalleryView()
        .preferredColorScheme(.light)
}
#endif
